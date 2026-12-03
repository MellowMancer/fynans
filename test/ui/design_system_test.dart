import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/adapters/blocs/recipients/recipient_names_cubit.dart';
import 'package:fynans/entities/payee.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/ui/widgets/date_range_selector.dart';
import 'package:fynans/use_cases/date_range_presets.dart';
import 'package:fynans/entities/monthly_summary.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';
import 'package:fynans/ui/widgets/transaction_list_widgets.dart';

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
  _dateRangeSelectorTests();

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

      // Section labels are set in capitals.
      expect(find.text('CUSTOM RANGE'), findsOneWidget);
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

      expect(find.text('ORIGINAL SMS'), findsOneWidget);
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
          sender: 'HDFCBK');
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
    });

    testWidgets('the card shows the recipient name, the details the text',
        (tester) async {
      final payees = FakePayeeRepository();
      await payees.merge(
          Payee(id: 'p1', name: 'John', createdAt: DateTime(2026)),
          aliases: {'john@okhdfc'});
      await tester.pumpWidget(BlocProvider(
        create: (_) => RecipientNamesCubit(payees),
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

      expect(find.text('ORIGINAL SMS'), findsNothing);
      expect(find.text(body), findsNothing);
      expect(find.text('From SMS'), findsOneWidget);
    });

    testWidgets('manual transaction shows no SMS block', (tester) async {
      await tester.pumpWidget(_host(
          TransactionListItem(transaction: aTransaction(party: 'Corner Cafe'))));

      await tester.tap(find.text('Corner Cafe').first);
      await tester.pumpAndSettle();

      expect(find.text('ORIGINAL SMS'), findsNothing);
      expect(find.text('Added manually'), findsOneWidget);
      // An outflow's counterparty is the recipient.
      expect(find.text('Recipient'), findsOneWidget);
      expect(find.text('Sender'), findsNothing);
    });

    testWidgets('the card names its kind in the chip', (tester) async {
      await tester.pumpWidget(_host(TransactionListItem(
          transaction: aTransaction(kind: TransactionKind.debt))));

      expect(find.text('DEBT'), findsOneWidget);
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

      expect(find.text('ORIGINAL SMS'), findsNothing);
      expect(find.text('From SMS'), findsOneWidget);
    });
  });

  group('SummaryCard', () {
    testWidgets('renders month, top spending and the tap-revealed flows',
        (tester) async {
      const summary = MonthlySummary(
        total: -1500,
        totalIncome: 5000,
        totalExpenses: 6500,
        topTags: {'food': 4000, 'travel': 2500},
        topGroups: {'goa trip': 2500},
      );

      await tester.pumpWidget(
        _host(
          Column(
            children: [
              StatementPeriodRow(
                month: DateTime(2026, 7),
                onSelectMonth: () {},
              ),
              const SummaryBody(summary: summary),
            ],
          ),
          height: 700,
        ),
      );

      expect(find.text('Jul 2026'), findsOneWidget);
      expect(find.text('TOP TAGS'), findsOneWidget);

      // The split is behind a tap on the net figure now.
      expect(find.text('INCOME'), findsNothing);
      await tester.tap(find.text('NET FOR THIS PERIOD'));
      await tester.pumpAndSettle();
      expect(find.text('INCOME'), findsOneWidget);
      expect(find.text('SPENT'), findsOneWidget);
      // A RenderFlex overflow would surface here.
      expect(tester.takeException(), isNull);
    });
  });
}

void _dateRangeSelectorTests() {
  group('DateRangeSelector', () {
    final now = DateTime(2026, 7, 15); // a Wednesday

    testWidgets('renders every preset chip', (tester) async {
      await tester.pumpWidget(
        _host(
          DateRangeSelector(
            selected: DateRangePreset.thisMonth,
            onChanged: (_, __) {},
            now: now,
          ),
        ),
      );

      for (final preset in DateRangePreset.values) {
        expect(find.text(preset.label), findsOneWidget,
            reason: '${preset.label} chip should be present');
      }
    });

    testWidgets('tapping a preset reports its resolved span', (tester) async {
      DateRange? got;
      DateRangePreset? gotPreset;

      await tester.pumpWidget(
        _host(
          DateRangeSelector(
            selected: DateRangePreset.thisMonth,
            now: now,
            onChanged: (range, preset) {
              got = range;
              gotPreset = preset;
            },
          ),
        ),
      );

      await tester.tap(find.text('Current FY'));
      await tester.pump();

      expect(gotPreset, DateRangePreset.currentFy);
      expect(got!.start, DateTime(2026, 4, 1));
      expect(got!.contains(DateTime(2027, 3, 31)), isTrue);
    });

    testWidgets('Today resolves to a single day', (tester) async {
      DateRange? got;
      await tester.pumpWidget(
        _host(
          DateRangeSelector(
            selected: DateRangePreset.thisMonth,
            now: now,
            onChanged: (range, _) => got = range,
          ),
        ),
      );

      await tester.tap(find.text('Today'));
      await tester.pump();

      expect(got!.isSingleDay, isTrue);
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
