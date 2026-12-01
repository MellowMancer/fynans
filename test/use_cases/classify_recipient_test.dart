import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/use_cases/classify_recipient.dart';

import '../support/builders.dart';

void main() {
  test('a card payment is a merchant', () {
    expect(
      classifyRecipient([aTransaction(party: 'Amazon', cardLast4: '1234')]),
      RecipientType.merchant,
    );
  });

  test('money both ways is a person', () {
    expect(
      classifyRecipient([
        aTransaction(party: 'John Bloke'),
        aTransaction(
            party: 'John Bloke',
            isInflow: true,
            kind: TransactionKind.income),
      ]),
      RecipientType.person,
    );
  });

  test('a refund back does not make a merchant a person', () {
    expect(
      classifyRecipient([
        aTransaction(party: 'Zomato Foods Pvt Ltd'),
        aTransaction(
            party: 'Zomato Foods Pvt Ltd',
            isInflow: true,
            kind: TransactionKind.refund),
      ]),
      RecipientType.merchant,
    );
  });

  test('business words and merchant UPI IDs lean merchant', () {
    expect(classifyRecipient([aTransaction(party: 'Sharma General Store')]),
        RecipientType.merchant);
    expect(classifyRecipient([aTransaction(party: 'paytmqr12345@paytm')]),
        RecipientType.merchant);
  });

  test('a phone-number UPI ID paid by IMPS leans person', () {
    expect(
      classifyRecipient([
        aTransaction(
            party: '9876543210@ybl',
            smsBody: 'Rs.500 sent by IMPS to 9876543210@ybl'),
      ]),
      RecipientType.person,
    );
  });

  test('weak signals stay unsorted', () {
    expect(classifyRecipient([aTransaction(party: 'Ravi')]),
        RecipientType.unsorted);
  });
}
