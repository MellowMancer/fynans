import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/cards/cards_cubit.dart';
import 'package:fynans/adapters/blocs/cards/cards_state.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/entities/monthly_summary.dart';
import 'package:fynans/entities/period.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/card_repository.dart';
import 'package:fynans/ports/card_statement_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/add_transaction_screen.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/utils/card_status_text.dart';
import 'package:fynans/ui/widgets/card_tile.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/period_bar.dart';
import 'package:fynans/ui/widgets/payment_due_banner.dart';
import 'package:fynans/ui/widgets/remove_card_dialog.dart';
import 'package:fynans/ui/widgets/retired_card_banner.dart';
import 'package:fynans/ui/widgets/transaction_list_widgets.dart';
import 'package:fynans/ui/widgets/transaction_swipe_row.dart';
import 'package:fynans/use_cases/payment_due_status.dart';
import 'package:fynans/use_cases/remove_card.dart';
import 'package:fynans/use_cases/spending_pace.dart';
import 'package:fynans/use_cases/summarise_transactions.dart';
import 'package:fynans/ui/widgets/transaction_summary.dart';

/// How far back a closing date can go.
const int _kMonthsHistoryYears = 5;

/// One card's all-time summary plus a period-scoped transaction list.
///
/// Available/spent/utilization stay all-time — a credit limit is a running
/// balance, not something that resets monthly, so that figure has to stay
/// primary. The period bar below it is a separate lens: "what did I spend
/// on this card in July". It is the Expenses tab's bar, swipe included.
///
/// Reads the [CardsCubit] provided by the pusher ([CardsScreen]) rather than
/// creating its own — one live subscription set per card, not two.
class CardDetailScreen extends StatefulWidget {
  const CardDetailScreen({super.key, required this.cardId});

  final int cardId;

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  /// The period that the figures and the list show. It starts on this month.
  Period _period = CalendarPeriod(PeriodUnit.month, DateTime.now());

  CardWithTransactions? _findCard(CardsState state) {
    if (state is! CardsLoadSuccess) return null;
    for (final c in [...state.cards, ...state.retired]) {
      if (c.summary.card.id == widget.cardId) return c;
    }
    return null;
  }

  List<Transaction> _transactionsInPeriod(List<Transaction> all) {
    final range = _period.range;
    return all.where((t) => range.contains(t.date)).toList();
  }

  RemoveCard _removeCardUseCase(BuildContext context) => RemoveCard(
        context.read<CardRepository>(),
        context.read<TransactionRepository>(),
        context.read<CardStatementRepository>(),
      );

  /// Asks [RemoveCard] how the card can leave the list, then lets the user
  /// choose. The screen closes, and a message says what happened.
  Future<void> _removeCard(
      BuildContext context, CardWithTransactions entry) async {
    final card = entry.summary.card;
    // Read everything that needs the context before the first await.
    final removeCard = _removeCardUseCase(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final removal = await removeCard.removalFor(card);
      if (!context.mounted) return;
      final String? result;
      switch (removal) {
        case CardRemoval.delete:
          result = await _confirmDelete(context, removeCard, card);
        case CardRemoval.retire:
          result = await _retire(context, removeCard, entry);
      }
      if (result == null) return;
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(result)));
    } catch (_) {
      _showFailure(messenger);
    }
  }

  /// Returns the result message, or null if the user cancels.
  Future<String?> _confirmDelete(
      BuildContext context, RemoveCard removeCard, PaymentCard card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${cardName(card)}?'),
        content: const Text('This card has no transactions and no statements.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
                foregroundColor: dialogContext.colors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return null;
    await removeCard.delete(card);
    return '${cardName(card)} is deleted.';
  }

  /// Returns the result message, or null if the user cancels.
  Future<String?> _retire(BuildContext context, RemoveCard removeCard,
      CardWithTransactions entry) async {
    final card = entry.summary.card;
    final now = DateTime.now();
    final choice = await RemoveCardDialog.show(
      context,
      card: card,
      transactions: entry.transactions,
      firstClosingDate: DateTime(now.year - _kMonthsHistoryYears),
    );
    if (choice == null) return null;

    final hides = hiddenTransactionsText(HiddenTransactions.of(
        entry.transactions, choice.status, choice.closingDate));
    if (choice.status == CardStatus.closed) {
      await removeCard.close(card, choice.closingDate);
      return '${cardName(card)} is closed. It hides $hides.';
    }
    await removeCard.untrack(card);
    return '${cardName(card)} is untracked. It hides $hides.';
  }

  Future<void> _restoreCard(BuildContext context, PaymentCard card) async {
    final removeCard = _removeCardUseCase(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await removeCard.restore(card);
      messenger.showSnackBar(
        SnackBar(content: Text('${cardName(card)} is restored.')),
      );
    } catch (_) {
      _showFailure(messenger);
    }
  }

  // Keep the message plain: the error text can contain SQL and card details.
  void _showFailure(ScaffoldMessengerState messenger) => messenger.showSnackBar(
        const SnackBar(
          content: Text('The card could not be changed. Try again.'),
        ),
      );

  @override
  Widget build(BuildContext context) {
    // Black cards with yellow as the accent, as on the cards page.
    return AppCardScope(
      tone: AppCardTone.ink,
      child: BlocBuilder<CardsCubit, CardsState>(
        builder: (context, state) {
          final entry = _findCard(state);
          final isActive = entry?.summary.card.status == CardStatus.active;

          return Scaffold(
            // No title: the card's issuer and number are on the card,
            // under its type.
            appBar: AppBar(
              actions: entry == null || !isActive
                  ? null
                  : [
                      IconButton(
                        icon: Icon(Icons.delete_outline_rounded,
                            color: context.colors.danger),
                        tooltip: 'Remove card',
                        onPressed: () => _removeCard(context, entry),
                      ),
                      AppSpacing.hGapSm,
                    ],
            ),
            floatingActionButton: entry == null || !isActive
                ? null
                : FloatingActionButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddTransactionScreen(card: entry.summary.card),
                      ),
                    ),
                    tooltip: 'Add transaction',
                    child: const Icon(Icons.add_rounded),
                  ),
            body: state is CardsLoadFailure
                ? AppErrorView(
                    title: 'Could not load the card',
                    message: state.error,
                    onRetry: context.read<CardsCubit>().loadCards,
                  )
                : entry == null
                    ? const AppLoading()
                    : _CardDetailBody(
                        entry: entry,
                        period: _period,
                        periodTransactions:
                            _transactionsInPeriod(entry.transactions),
                        onPeriodChanged: (period) =>
                            setState(() => _period = period),
                        onRestore: () =>
                            _restoreCard(context, entry.summary.card),
                      ),
          );
        },
      ),
    );
  }
}

class _CardDetailBody extends StatelessWidget {
  const _CardDetailBody({
    required this.entry,
    required this.period,
    required this.periodTransactions,
    required this.onPeriodChanged,
    required this.onRestore,
  });

  final CardWithTransactions entry;
  final Period period;
  final List<Transaction> periodTransactions;
  final ValueChanged<Period> onPeriodChanged;

  /// Restores a closed or untracked card.
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    // The period's spending only — never available/utilization, which stay
    // all-time on the CardTile above.
    final summary = summariseTransactions(periodTransactions);
    final isDebit = entry.summary.card.type == CardType.debit;

    // Opening one row closes the row that is open.
    return SlidableAutoCloseBehavior(
        child: ListView(
      padding: AppSpacing.pageInsets,
      children: [
        // A retired card shows what it hides instead of its figures.
        if (entry.hidden case final hidden?)
          RetiredCardBanner(
            card: entry.summary.card,
            hidden: hidden,
            onRestore: onRestore,
          )
        else ...[
          // The card's type in block letters over the card, as on a
          // person's page.
          HeroLabel(
            label: entry.summary.card.type.name,
            icon: Icons.credit_card,
            cardColor: AppCard.inkFillOf(context),
            child: CardTile(
              summary: entry.summary,
              // The card's own inset already clears part of the label.
              topInset: HeroLabel.overlap - AppSpacing.sm,
              showType: false,
            ),
          ),
          if (entry.latestStatement case final statement?) ...[
            AppSpacing.gapMd,
            PaymentDueBanner(
              statement: statement,
              status: paymentDueStatus(statement, entry.transactions,
                  today: DateTime.now()),
            ),
          ],
        ],
        AppSpacing.gapXl,
        PeriodBar(
          period: period,
          onChanged: onPeriodChanged,
          ghost: TransactionTotals(
              summary: MonthlySummary.empty, ghost: true, showStats: isDebit),
          child: TransactionTotals(
            summary: summary,
            pace: isDebit
                ? spendingPace(
                    period.range, summary.totalExpenses, DateTime.now())
                : null,
            // A credit card shows the money spent alone: what came in and
            // the net mean little on a card that is paid off as a whole.
            showStats: isDebit,
          ),
        ),
        AppSpacing.gapMd,
        const Divider(),
        AppSpacing.gapMd,
        if (periodTransactions.isEmpty)
          AppEmptyState(
            icon: Icons.receipt_long_outlined,
            title: entry.transactions.isEmpty
                ? 'No transactions yet'
                : 'No transactions in this period',
            message: entry.transactions.isEmpty
                ? 'Card spends matched from SMS, or added manually, will '
                    'show up here.'
                : 'Nothing on this card in this period.',
          )
        else
          ...withDayHeaders(
            periodTransactions,
            // Slides to Edit, Delete and Cancel; cut off at the page gutter.
            (t) => TransactionSwipeRow(
                key: ValueKey(t.id),
                transaction: t,
                overhang: 0,
                underDayHeader: true),
          ),
      ],
    ));
  }
}
