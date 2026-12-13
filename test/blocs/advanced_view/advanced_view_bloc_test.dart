import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/advanced_view/advanced_view_bloc.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/grouping_option.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/entities/transaction_filter.dart';
import 'package:fynans/entities/period.dart';
import 'package:mocktail/mocktail.dart';
import '../../fakes/fake_payee_repository.dart';
import '../../fakes/fake_transaction_repository.dart';
import '../../fakes/mock_transaction_repository.dart';
import '../../support/builders.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(DateRange.month(DateTime(2026)));
    registerFallbackValue(const TransactionFilter.empty());
  });

  group('AdvancedViewBloc defaults', () {
    test('starts on This Month covering the current calendar month', () {
      final repo = MockTransactionRepository();
      final bloc = AdvancedViewBloc(repo);
      addTearDown(bloc.close);

      final state = bloc.state as AdvancedViewLoadSuccess;
      final now = DateTime.now();

      expect(state.period, isA<CalendarPeriod>());
      expect(state.range.start, DateTime(now.year, now.month, 1));
      expect(state.range.contains(now), isTrue);
      expect(state.range.isSingleDay, isFalse,
          reason: 'should be the whole month, not just today');
      expect(state.groupingHierarchy, isEmpty,
          reason: 'no grouping: the transactions list flat');
    });
  });

  group('AdvancedViewBloc recovery', () {
    test('a stream failure is not terminal — a range change still refetches',
        () async {
      final controllers = <StreamController<List<Transaction>>>[];
      final repo = MockTransactionRepository();
      when(() => repo.listenToTransactionsInRange(
            range: any(named: 'range'),
            filter: any(named: 'filter'),
          )).thenAnswer((_) {
        final controller = StreamController<List<Transaction>>();
        controllers.add(controller);
        addTearDown(controller.close);
        return controller.stream;
      });

      final bloc = AdvancedViewBloc(
        repo,
        initialPeriod: CalendarPeriod(PeriodUnit.month, DateTime(2026, 7)),
      );
      addTearDown(bloc.close);

      bloc.add(AdvancedViewDataFetched());
      await Future<void>.delayed(Duration.zero);
      controllers[0].addError(StateError('boom'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, isA<AdvancedViewFailure>());

      // From the failure state the user changes the range; this must recover.
      bloc.add(AdvancedViewPeriodChanged(
          CalendarPeriod(PeriodUnit.month, DateTime(2026, 6))));
      await Future<void>.delayed(Duration.zero);
      controllers.last.add([aTransaction(amount: 10, date: DateTime(2026, 6, 2))]);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, isA<AdvancedViewLoadSuccess>(),
          reason: 'failure must not be a dead end');
      expect((bloc.state as AdvancedViewLoadSuccess).range.start,
          DateTime(2026, 6, 1));
    });

    test('a snapshot queued before a range change cannot revert it', () async {
      final controllers = <StreamController<List<Transaction>>>[];
      final repo = MockTransactionRepository();
      when(() => repo.listenToTransactionsInRange(
            range: any(named: 'range'),
            filter: any(named: 'filter'),
          )).thenAnswer((_) {
        final controller = StreamController<List<Transaction>>();
        controllers.add(controller);
        addTearDown(controller.close);
        return controller.stream;
      });

      final bloc = AdvancedViewBloc(
        repo,
        initialPeriod: CalendarPeriod(PeriodUnit.month, DateTime(2026, 7)),
      );
      addTearDown(bloc.close);

      bloc.add(AdvancedViewDataFetched());
      await Future<void>.delayed(Duration.zero);
      controllers[0].add([aTransaction(amount: 10, date: DateTime(2026, 7, 1))]);
      await Future<void>.delayed(Duration.zero);

      // Queue the range change, then let the OLD subscription deliver.
      bloc.add(AdvancedViewPeriodChanged(
          CalendarPeriod(PeriodUnit.month, DateTime(2026, 6))));
      controllers[0].add([aTransaction(amount: 99, date: DateTime(2026, 7, 2))]);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final state = bloc.state;
      if (state is AdvancedViewLoadSuccess) {
        expect(state.range.start, DateTime(2026, 6, 1),
            reason: 'a stale snapshot must not restore the previous range');
      }
    });

    test('the snapshot period lags a period change until its figures arrive',
        () async {
      final controllers = <StreamController<List<Transaction>>>[];
      final repo = MockTransactionRepository();
      when(() => repo.listenToTransactionsInRange(
            range: any(named: 'range'),
            filter: any(named: 'filter'),
          )).thenAnswer((_) {
        final controller = StreamController<List<Transaction>>();
        controllers.add(controller);
        addTearDown(controller.close);
        return controller.stream;
      });
      final july = CalendarPeriod(PeriodUnit.month, DateTime(2026, 7));
      final june = july.shift(-1);
      final bloc = AdvancedViewBloc(repo, initialPeriod: july);
      addTearDown(bloc.close);
      final successes = <AdvancedViewLoadSuccess>[];
      bloc.stream
          .listen((s) => s is AdvancedViewLoadSuccess ? successes.add(s) : null);

      bloc.add(AdvancedViewDataFetched());
      await Future<void>.delayed(Duration.zero);
      controllers.last.add([aTransaction(date: DateTime(2026, 7, 1))]);
      await Future<void>.delayed(Duration.zero);
      expect(successes.last.snapshotPeriod, july);

      bloc.add(AdvancedViewPeriodChanged(june));
      await Future<void>.delayed(Duration.zero);
      expect(successes.last.period, june);
      expect(successes.last.snapshotPeriod, july,
          reason: "the figures are still July's");

      controllers.last.add([aTransaction(date: DateTime(2026, 6, 1))]);
      await Future<void>.delayed(Duration.zero);
      expect(successes.last.snapshotPeriod, june);
    });
  });

  group('AdvancedViewBloc reactivity', () {
    late MockTransactionRepository repo;

    setUp(() => repo = MockTransactionRepository());

    test('re-emits success state on each stream snapshot', () async {
      final controller = StreamController<List<Transaction>>();
      addTearDown(controller.close);
      when(() => repo.listenToTransactionsInRange(
            range: any(named: 'range'),
            filter: any(named: 'filter'),
          )).thenAnswer((_) => controller.stream);

      final bloc = AdvancedViewBloc(repo,
          initialPeriod: CalendarPeriod(PeriodUnit.month, DateTime(2026, 7)));
      addTearDown(bloc.close);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AdvancedViewLoading>(),
          isA<AdvancedViewLoadSuccess>()
              .having((s) => s.summary.totalExpenses, 'totalExpenses', 100)
              .having((s) => s.transactions.length, 'count', 1),
          isA<AdvancedViewLoadSuccess>()
              .having((s) => s.summary.totalExpenses, 'totalExpenses', 300)
              .having((s) => s.transactions.length, 'count', 2),
        ]),
      );

      bloc.add(AdvancedViewDataFetched());
      await Future<void>.delayed(Duration.zero);
      controller.add([aTransaction(amount: 100, date: DateTime(2026, 7, 5))]);
      await Future<void>.delayed(Duration.zero);
      // Simulate a second box write producing a new snapshot.
      controller.add([
        aTransaction(amount: 100, date: DateTime(2026, 7, 5)),
        aTransaction(amount: 200, date: DateTime(2026, 7, 6)),
      ]);

      await expectation;
    });

    test('forwards stream errors to AdvancedViewFailure', () async {
      final controller = StreamController<List<Transaction>>();
      addTearDown(controller.close);
      when(() => repo.listenToTransactionsInRange(
            range: any(named: 'range'),
            filter: any(named: 'filter'),
          )).thenAnswer((_) => controller.stream);

      final bloc = AdvancedViewBloc(repo,
          initialPeriod: CalendarPeriod(PeriodUnit.month, DateTime(2026, 7)));
      addTearDown(bloc.close);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AdvancedViewLoading>(),
          isA<AdvancedViewFailure>()
              .having((s) => s.error, 'error', contains('boom')),
        ]),
      );

      bloc.add(AdvancedViewDataFetched());
      await Future<void>.delayed(Duration.zero);
      controller.addError(StateError('boom'));

      await expectation;
    });

    test('cancels the previous subscription on range change', () async {
      final controllers = <StreamController<List<Transaction>>>[];
      when(() => repo.listenToTransactionsInRange(
            range: any(named: 'range'),
            filter: any(named: 'filter'),
          )).thenAnswer((_) {
        final controller = StreamController<List<Transaction>>();
        controllers.add(controller);
        addTearDown(controller.close);
        return controller.stream;
      });

      final bloc = AdvancedViewBloc(repo,
          initialPeriod: CalendarPeriod(PeriodUnit.month, DateTime(2026, 7)));
      addTearDown(bloc.close);

      bloc.add(AdvancedViewDataFetched());
      await Future<void>.delayed(Duration.zero);
      // Reach a success state so AdvancedViewPeriodChanged is not gated out.
      controllers[0].add([aTransaction(amount: 10, date: DateTime(2026, 7, 1))]);
      await Future<void>.delayed(Duration.zero);
      bloc.add(AdvancedViewPeriodChanged(
          CalendarPeriod(PeriodUnit.month, DateTime(2026, 8))));
      await Future<void>.delayed(Duration.zero);

      expect(controllers, hasLength(2));
      expect(controllers[0].hasListener, isFalse,
          reason: 'prior subscription cancelled on re-fetch');
      expect(controllers[1].hasListener, isTrue);
    });
  });

  test('the party level regroups under a person name after a merge', () async {
    final july = DateTime(2026, 7, 5);
    final transactions = FakeTransactionRepository()
      ..seed([
        aTransaction(party: 'john@okhdfc', date: july),
        aTransaction(party: 'JOHN BLOKE', date: july),
      ]);
    final payees = FakePayeeRepository();
    final bloc = AdvancedViewBloc(transactions,
        payees: payees, initialPeriod: CalendarPeriod(PeriodUnit.month, july));
    addTearDown(bloc.close);

    List<String> names() => (bloc.state as AdvancedViewLoadSuccess)
        .hierarchicalData
        .map((n) => n.name)
        .toList();
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    bloc.add(AdvancedViewHierarchyChanged([GroupingOption.people]));
    await settle();
    await settle();
    expect(names(), unorderedEquals(['john@okhdfc', 'JOHN BLOKE']));

    await payees.merge(Payee(id: 'p1', name: 'John', createdAt: july),
        aliases: {'john@okhdfc', 'john bloke'});
    await settle();
    expect(names(), ['John']);
  });
}
