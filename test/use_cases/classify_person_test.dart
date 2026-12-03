import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/use_cases/classify_person.dart';

import '../support/builders.dart';

void main() {
  test('a card payment is a merchant', () {
    expect(
      classifyPerson([aTransaction(party: 'Amazon', cardLast4: '1234')]),
      PersonType.merchant,
    );
  });

  test('money both ways is a person', () {
    expect(
      classifyPerson([
        aTransaction(party: 'John Bloke'),
        aTransaction(
            party: 'John Bloke',
            isInflow: true,
            kind: TransactionKind.income),
      ]),
      PersonType.person,
    );
  });

  test('a refund back does not make a merchant a person', () {
    expect(
      classifyPerson([
        aTransaction(party: 'Zomato Foods Pvt Ltd'),
        aTransaction(
            party: 'Zomato Foods Pvt Ltd',
            isInflow: true,
            kind: TransactionKind.refund),
      ]),
      PersonType.merchant,
    );
  });

  test('business words and merchant UPI IDs lean merchant', () {
    expect(classifyPerson([aTransaction(party: 'Sharma General Store')]),
        PersonType.merchant);
    expect(classifyPerson([aTransaction(party: 'paytmqr12345@paytm')]),
        PersonType.merchant);
  });

  test('a phone-number UPI ID paid by IMPS leans person', () {
    expect(
      classifyPerson([
        aTransaction(
            party: '9876543210@ybl',
            smsBody: 'Rs.500 sent by IMPS to 9876543210@ybl'),
      ]),
      PersonType.person,
    );
  });

  test('weak signals stay unsorted', () {
    expect(classifyPerson([aTransaction(party: 'Ravi')]),
        PersonType.unsorted);
  });
}
