import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/adapters/blocs/people/person_names_cubit.dart';
import 'package:fynans/entities/payee.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/period.dart';
import 'package:fynans/ui/widgets/period_bar.dart';
import 'package:fynans/ui/widgets/period_sheet.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/payment_due_banner.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';

import '../fakes/fake_payee_repository.dart';
import '../fakes/fake_settings_repository.dart';
import '../support/builders.dart';

Widget _host(Widget child, {double? height, bool developerMode = false}) {
  return BlocProvider(
    create: (_) =>
        DeveloperModeCubit(FakeSettingsRepository(), initial: developerMode),
    child: MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: SizedBox(height: height, width: 400, child: child),
      ),
    ),
  );
}

void main() {
  _periodTests();

  group('Fmt', () {
    test('capitalize is empty-safe', () {
      expect(Fmt.capitalize(''), '');
      expect(Fmt.capitalize('food'), 'Food');
      expect(Fmt.capitalizeAll(['food', 'travel']), 'Food, Travel');
    });

    test('months are always the three-letter abbreviation', () {
      final july = DateTime(2026, 7, 15);
      expect(Fmt.monthYear(july), 'Jul 2026');
      expect(Fmt.monthYear(july), isNot(contains('July')));
      expect(Fmt.dayMonth(july), '15 Jul');
      expect(Fmt.fullDate(july), '15 Jul 2026');
    });

    test('party is labelled by direction', () {
      expect(Fmt.partyLabel(isInflow: true), 'Sender');
      expect(Fmt.partyLabel(isInflow: false), 'Recipient');
    });

    test('money renders the currency symbol and sign', () {
      expect(Fmt.money(1234.5), contains('₹'));
      expect(Fmt.money(-10), startsWith('-'));
      expect(Fmt.money(10, signed: true), startsWith('+'));
      expect(Fmt.money(1234.5, decimals: 0), isNot(contains('.')));
    });
  });

  group('mono is always upper-case', () {
    testWidgets('MonoText upper-cases its text', (tester) async {
      await tester.pumpWidget(
        _host(const Center(child: MonoText('Software and Applications'))),
      );

      expect(find.text('SOFTWARE AND APPLICATIONS'), findsOneWidget);
      expect(find.text('Software and Applications'), findsNothing);
    });

    testWidgets('mono AppKeyValue is upper-cased, the title is not',
        (tester) async {
      await tester.pumpWidget(
        _host(
          const AppCard(
            title: 'Corner Cafe',
            child: AppKeyValue(
              label: 'Official title',
              value: 'Addendum one',
              mono: true,
            ),
          ),
        ),
      );

      // The title keeps its natural casing…
      expect(find.text('Corner Cafe'), findsOneWidget);
      // …while every mono string is upper-cased.
      expect(find.text('ADDENDUM ONE'), findsOneWidget);
    });

    testWidgets('non-mono AppKeyValue keeps natural casing', (tester) async {
      await tester.pumpWidget(
        _host(
          const AppKeyValue(label: 'Party', value: 'Corner Cafe'),
        ),
      );

      expect(find.text('Corner Cafe'), findsOneWidget);
    });
  });

  group('design system renders', () {
    testWidgets('disabled AppButton does not fire', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        _host(
          Center(
            child: AppButton(
              label: 'Save',
              loading: true,
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Save'));
      expect(pressed, isFalse);
    });

  });

  group('shared sheet parts', () {
    testWidgets('AppSearchField reports trimmed text and clears it',
        (tester) async {
      final seen = <String>[];
      await tester.pumpWidget(
          _host(AppSearchField(hint: 'Search', onChanged: seen.add)));

      await tester.enterText(find.byType(TextField), '  cafe ');
      await tester.pump();
      expect(seen.last, 'cafe');

      await tester.tap(find.byTooltip('Clear'));
      await tester.pump();
      expect(seen.last, '');
      expect(find.byTooltip('Clear'), findsNothing);
    });

    testWidgets('AppSheet shows its eyebrow, title, body and actions',
        (tester) async {
      await tester.pumpWidget(_host(
        AppSheet(
          eyebrow: 'Custom range',
          title: 'Pick a date',
          body: const Text('Body'),
          actions: AppSheetActions(
            secondaryLabel: 'Cancel',
            onSecondary: () {},
            primaryLabel: 'Apply',
            onPrimary: () {},
          ),
        ),
        height: 400,
      ));

      // Section labels keep the casing they are given.
      expect(find.text('Custom range'), findsOneWidget);
      expect(find.text('Pick a date'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
      expect(find.text('Apply'), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(2));
    });

    testWidgets('AppPromptCard calls the answer that was tapped',
        (tester) async {
      String? answer;
      await tester.pumpWidget(_host(AppPromptCard(
        label: 'Detected card',
        question: 'Is this your card?',
        detail: 'Seen 2 Jul',
        noLabel: 'Not mine',
        onNo: () => answer = 'no',
        yesLabel: 'Add card',
        onYes: () => answer = 'yes',
      )));

      await tester.tap(find.text('Not mine'));
      expect(answer, 'no');
      await tester.tap(find.text('Add card'));
      expect(answer, 'yes');
    });
  });

  group('TransactionListItem original SMS', () {
    const body = 'Rs.250.00 debited from a/c XX1234 at Corner Cafe.';

    testWidgets('developer mode shows the SMS of an auto-imported transaction',
        (tester) async {
      await tester.pumpWidget(
        _host(
            TransactionListItem(
                transaction: aTransaction(
                    amount: 250,
                    party: 'Corner Cafe',
                    smsId: 'abc123',
                    smsBody: body)),
            developerMode: true),
      );

      await tester.tap(find.text('Corner Cafe').first);
      await tester.pumpAndSettle();

      expect(find.text('Original SMS'), findsOneWidget);
      expect(find.text(body), findsOneWidget);
      expect(find.text('From SMS'), findsOneWidget);
    });

    testWidgets('the details show the values parsed from the SMS',
        (tester) async {
      final parsed = aTransaction(
          party: 'Corner Cafe',
          smsId: 'abc123',
          bank: 'HDFC',
          accountLast4: '5678',
          cardLast4: '1234',
          balanceAfter: 9000,
          sender: 'HDFCBK')
        // An inflow, so that the party row is also labelled "Sender".
        ..isInflow = true;
      await tester.pumpWidget(_host(TransactionListItem(transaction: parsed)));
      await tester.tap(find.text('Corner Cafe').first);
      await tester.pumpAndSettle();

      expect(find.text('HDFC'), findsOneWidget);
      expect(find.text('••5678'), findsOneWidget);
      expect(find.text('••1234'), findsOneWidget);
      expect(find.text(Fmt.money(9000)), findsOneWidget);
      // The sender is a developer detail.
      expect(find.text('HDFCBK'), findsNothing);

      // Turning developer mode on shows it in the card that is already open.
      await tester
          .element(find.byType(TransactionListItem))
          .read<DeveloperModeCubit>()
          .set(true);
      await tester.pumpAndSettle();
      expect(find.text('HDFCBK'), findsOneWidget);
      expect(find.text('SMS sender'), findsOneWidget);
      expect(find.text('Sender'), findsOneWidget,
          reason: 'one row for the party, one for the SMS sender');
    });

    testWidgets('the card shows the person name, the details the text',
        (tester) async {
      final payees = FakePayeeRepository();
      await payees.merge(
          Payee(id: 'p1', name: 'John', createdAt: DateTime(2026)),
          aliases: {'john@okhdfc'});
      await tester.pumpWidget(BlocProvider(
        create: (_) => PersonNamesCubit(payees),
        child: _host(TransactionListItem(
            transaction: aTransaction(party: 'john@okhdfc'))),
      ));
      await tester.pumpAndSettle();
      expect(find.text('John'), findsOneWidget);
      expect(find.text('john@okhdfc'), findsNothing);

      await tester.tap(find.text('John'));
      await tester.pumpAndSettle();
      expect(find.text('john@okhdfc'), findsOneWidget);
    });

    testWidgets('a manual entry shows no parsed values', (tester) async {
      await tester.pumpWidget(_host(
          TransactionListItem(transaction: aTransaction(party: 'Corner Cafe'))));
      await tester.tap(find.text('Corner Cafe').first);
      await tester.pumpAndSettle();

      for (final label in ['Bank', 'Account', 'Card', 'Balance after']) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });

    testWidgets('without developer mode the SMS stays hidden', (tester) async {
      await tester.pumpWidget(
        _host(TransactionListItem(
            transaction: aTransaction(
                party: 'Corner Cafe', smsId: 'abc123', smsBody: body))),
      );

      await tester.tap(find.text('Corner Cafe').first);
      await tester.pumpAndSettle();

      expect(find.text('Original SMS'), findsNothing);
      expect(find.text(body), findsNothing);
      expect(find.text('From SMS'), findsOneWidget);
    });

    testWidgets('manual transaction shows no SMS block', (tester) async {
      await tester.pumpWidget(_host(
          TransactionListItem(transaction: aTransaction(party: 'Corner Cafe'))));

      await tester.tap(find.text('Corner Cafe').first);
      await tester.pumpAndSettle();

      expect(find.text('Original SMS'), findsNothing);
      expect(find.text('Added manually'), findsOneWidget);
      // An outflow's counterparty is the person.
      expect(find.text('Recipient'), findsOneWidget);
      expect(find.text('Sender'), findsNothing);
    });

    testWidgets('the card names its kind in the notch, closed and open',
        (tester) async {
      await tester.pumpWidget(_host(TransactionListItem(
          transaction:
              aTransaction(party: 'Corner Cafe', kind: TransactionKind.debt))));
      expect(find.text('Debt'), findsOneWidget);

      await tester.tap(find.text('Corner Cafe'));
      await tester.pumpAndSettle();

      expect(find.text('Debt'), findsOneWidget);
    });

    testWidgets('the closed card sets its time in mono, the party in sans',
        (tester) async {
      final t = aTransaction(
          party: 'Corner Cafe', date: DateTime(2026, 7, 12, 14));
      await tester.pumpWidget(
          _host(TransactionListItem(transaction: t, underDayHeader: true)));

      final time = tester.widget<Text>(find.text(' - ${Fmt.time(t.date)}'));
      final party = tester.widget<Text>(find.text('Corner Cafe'));
      expect(time.style?.fontFamily, AppTypography.iosevka);
      expect(party.style?.fontFamily, AppTypography.sunflower);
    });

    testWidgets('the closed row shows whole rupees', (tester) async {
      await tester.pumpWidget(_host(TransactionListItem(
          transaction: aTransaction(
              amount: 1234.5, isInflow: true, kind: TransactionKind.income))));

      expect(find.text('+${Fmt.money(1234.5, decimals: 0)}'), findsOneWidget);
    });

    testWidgets('inflow labels the counterparty as sender', (tester) async {
      final credit = aTransaction(party: 'Corner Cafe')..isInflow = true;
      await tester.pumpWidget(_host(TransactionListItem(transaction: credit)));

      await tester.tap(find.text('Corner Cafe').first);
      await tester.pumpAndSettle();

      expect(find.text('Sender'), findsOneWidget);
      expect(find.text('Recipient'), findsNothing);
    });

    testWidgets('auto-imported record with no stored body is skipped',
        (tester) async {
      await tester.pumpWidget(
        _host(TransactionListItem(
            transaction: aTransaction(party: 'Corner Cafe', smsId: 'legacy'))),
      );

      await tester.tap(find.text('Corner Cafe').first);
      await tester.pumpAndSettle();

      expect(find.text('Original SMS'), findsNothing);
      expect(find.text('From SMS'), findsOneWidget);
    });
  });
}

void _periodTests() {
  final now = DateTime(2026, 7, 15); // a Wednesday

  testWidgets('the period sheet offers the units and picks one around today',
      (tester) async {
    Period? got;
    await tester.pumpWidget(_host(Builder(
      builder: (context) => TextButton(
        onPressed: () async => got = await showPeriodSheet(
          context: context,
          current: CalendarPeriod(PeriodUnit.month, now),
          now: now,
        ),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    for (final unit in PeriodUnit.values) {
      expect(find.text(unit.label), findsOneWidget);
    }
    expect(find.text('Pick dates…'), findsOneWidget);

    await tester.tap(find.text('FY'));
    await tester.pumpAndSettle();
    expect(got!.range.start, DateTime(2026, 4, 1));
  });

  testWidgets('the period bar swipes back, but not past today', (tester) async {
    Period? got;
    final period = CalendarPeriod(PeriodUnit.month, now);
    await tester.pumpWidget(_host(PeriodBar(
      period: period,
      now: now,
      onChanged: (p) => got = p,
      child: const Text('net'),
    )));
    expect(find.text('This month'), findsOneWidget);

    await tester.fling(find.text('net'), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(got, isNull, reason: 'the next month has not started');

    await tester.fling(find.text('net'), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(got, period.shift(-1));
  });

  test('periodLabel names past and repeating periods', () {
    expect(
        periodLabel(CalendarPeriod(PeriodUnit.month, DateTime(2026, 3)), now),
        'Mar 2026');
    expect(periodLabel(CalendarPeriod(PeriodUnit.fy, DateTime(2025, 5)), now),
        'FY 2025–26');
    expect(
        periodLabel(
            MonthlyWindow(fromDay: 1, toDay: 14, month: DateTime(2026, 3)),
            now),
        '1 – 14 Mar 2026 · monthly');
  });

  group('money tiles', () {
    testWidgets('a tile shows whole rupees; a bill due keeps its paise',
        (tester) async {
      await tester.pumpWidget(_host(Column(children: [
        const AppMetricTile(label: 'Spent', amount: 1234.56),
        PaymentDueBanner(
            statement: aStatement(totalDue: 4321.5, minimumDue: 216.07)),
      ])));

      expect(find.textContaining(Fmt.money(1234.56, decimals: 0),
          findRichText: true), findsOneWidget);
      expect(find.textContaining(Fmt.money(4321.5), findRichText: true),
          findsOneWidget);
      expect(find.textContaining(Fmt.money(216.07), findRichText: true),
          findsOneWidget);
    });
  });

  group('Fmt.range', () {
    test('collapses shared month and year', () {
      expect(
        Fmt.range(DateRange.month(DateTime(2026, 7))),
        '1 – 31 Jul 2026',
      );
      expect(Fmt.range(DateRange.day(DateTime(2026, 7, 15))), '15 Jul 2026');
      expect(
        Fmt.range(
            DateRange.spanning(DateTime(2026, 4, 1), DateTime(2027, 3, 31))),
        '1 Apr 2026 – 31 Mar 2027',
      );
    });
  });
}
