import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/hierarchy_node.dart';
import 'package:fynans/entities/monthly_summary.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/transaction_list_widgets.dart';

import '../support/builders.dart';

HierarchyNode _group(String name) => HierarchyNode(
      name: name,
      summary: MonthlySummary.empty,
      transactionCount: 2,
      transactions: [aTransaction(party: '$name 1'), aTransaction(party: '$name 2')],
    );

void main() {
  testWidgets('an open group stays open when the next period reorders it',
      (tester) async {
    Future<void> show(List<HierarchyNode> nodes) => tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: HierarchicalTransactionList(nodes: nodes)),
          ),
        );

    await show([_group('Food'), _group('Travel')]);
    await tester.tap(find.text('Travel'));
    await tester.pumpAndSettle();
    expect(find.text('Travel 1'), findsOneWidget);

    // The next month: Travel now leads, and Food is second.
    await show([_group('Travel'), _group('Food')]);
    await tester.pumpAndSettle();

    expect(find.text('Travel 1'), findsOneWidget, reason: 'Travel stays open');
    expect(find.text('Food 1'), findsNothing, reason: 'Food stays closed');
  });
}
