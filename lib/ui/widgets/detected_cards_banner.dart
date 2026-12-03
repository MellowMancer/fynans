import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/entities/detected_card.dart';
import 'package:fynans/ports/detected_card_repository.dart';
import 'package:fynans/ui/screens/add_card_screen.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// "Is this your card?" prompts for cards seen in SMS but not registered.
/// Renders nothing when there's nothing pending — sits above the card list
/// on [CardsScreen] regardless of whether any cards are registered yet.
class DetectedCardsBanner extends StatelessWidget {
  const DetectedCardsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DetectedCard>>(
      stream: context.read<DetectedCardRepository>().watchPending(),
      builder: (context, snapshot) {
        final cards = snapshot.data ?? const <DetectedCard>[];
        // A zero-size child, not a padded-but-empty box — this sits above a
        // BlocBuilder that has its own empty/loading states to render.
        if (cards.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.gutter,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final card in cards)
                Padding(
                  padding: AppSpacing.cardGapInsets,
                  child: _DetectedCardCard(card: card),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DetectedCardCard extends StatelessWidget {
  const _DetectedCardCard({required this.card});

  final DetectedCard card;

  /// What the prompt asks, by what the SMS named.
  static String _question(DetectedCard c) => switch (c.type) {
        SightingType.creditCard =>
          'Is this your ${c.issuerGuess} credit card ending ${c.last4}?',
        SightingType.debitCard =>
          'Is this your ${c.issuerGuess} debit card ending ${c.last4}?',
        SightingType.account => 'Add the debit card for your '
            '${c.issuerGuess} account ending ${c.accountLast4}?',
      };

  @override
  Widget build(BuildContext context) {
    return AppPromptCard(
      label: card.type == SightingType.account
          ? 'Detected account'
          : 'Detected card',
      question: _question(card),
      detail: card.sightingCount > 1
          ? 'Seen ${card.sightingCount} times, most recently '
              '${Fmt.dayMonth(card.lastSeen)}'
          : 'Seen ${Fmt.dayMonth(card.lastSeen)}',
      noLabel: 'Not mine',
      onNo: () => context.read<DetectedCardRepository>().dismiss(card),
      yesLabel: 'Add card',
      onYes: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddCardScreen(fromDetection: card),
        ),
      ),
    );
  }
}
