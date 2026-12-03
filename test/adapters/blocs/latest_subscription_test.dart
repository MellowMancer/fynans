import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/latest_subscription.dart';

void main() {
  test('only the latest stream delivers, and none after dispose', () async {
    final old = StreamController<int>();
    final current = StreamController<int>();
    addTearDown(old.close);
    addTearDown(current.close);
    final seen = <int>[];
    final latest = LatestSubscription<int>();

    await latest.switchTo(() => old.stream, onData: seen.add);
    old.add(1);
    await pumpEventQueue();
    await latest.switchTo(() => current.stream, onData: seen.add);
    // A replaced stream is no longer heard.
    old.add(2);
    current.add(3);
    await pumpEventQueue();
    expect(seen, [1, 3]);
    expect(old.hasListener, isFalse);

    await latest.dispose();
    current.add(4);
    await pumpEventQueue();
    expect(seen, [1, 3]);
    expect(current.hasListener, isFalse);
  });

  test('errors reach onError while the stream is the latest', () async {
    final source = StreamController<int>();
    addTearDown(source.close);
    Object? failure;
    final latest = LatestSubscription<int>();

    await latest.switchTo(() => source.stream,
        onData: (_) {}, onError: (error) => failure = error);
    source.addError(StateError('boom'));
    await pumpEventQueue();

    expect(failure, isA<StateError>());
  });
}
