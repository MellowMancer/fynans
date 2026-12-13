import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/ui/utils/action_toast.dart';

void main() {
  Future<ScaffoldMessengerState> messenger(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    return tester.state(find.byType(ScaffoldMessenger));
  }

  testWidgets('an action that works shows its done toast', (tester) async {
    final ok = await runWithToast(await messenger(tester), () async {},
        done: 'Merged into Ravi', failed: 'Could not merge');
    await tester.pump();

    expect(ok, isTrue);
    expect(find.text('Merged into Ravi'), findsOneWidget);
  });

  testWidgets('an action that fails shows the plain message, not the error',
      (tester) async {
    final ok = await runWithToast(
      await messenger(tester),
      () async => throw StateError('SQL error: UPDATE payees SET name = Ravi'),
      done: 'Merged into Ravi',
      failed: 'Could not merge',
    );
    await tester.pump();

    expect(ok, isFalse);
    expect(find.text('Could not merge'), findsOneWidget);
    expect(find.textContaining('SQL'), findsNothing);
  });

  testWidgets('no done text means no toast when it works', (tester) async {
    await runWithToast(await messenger(tester), () async {},
        failed: 'Could not pin');
    await tester.pump();

    expect(find.byType(SnackBar), findsNothing);
  });
}
