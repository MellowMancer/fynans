import 'dart:async';

/// One live subscription at a time. [switchTo] cancels the current
/// subscription before it listens to the new stream, and drops any event
/// that a replaced stream delivers late, so that a slow old query cannot
/// overwrite the newer one.
class LatestSubscription<T> {
  StreamSubscription<T>? _subscription;

  /// Bumped by each switch and by [dispose]: an event from an older stream
  /// carries an older number, and is dropped.
  int _generation = 0;

  /// Cancels the current subscription, then opens a stream with [open] and
  /// listens to it. [onData] and [onError] run only while that stream is the
  /// latest.
  ///
  /// [onStart] runs once the old subscription is cancelled, just before the
  /// new one starts: the place to emit a loading state. It runs after an
  /// await, so it never fires in the middle of the caller's own frame, such
  /// as a page swipe.
  Future<void> switchTo(
    Stream<T> Function() open, {
    void Function()? onStart,
    required void Function(T data) onData,
    void Function(Object error)? onError,
  }) async {
    final generation = ++_generation;
    await _subscription?.cancel();
    // A newer switch, or a dispose, came while this one waited.
    if (generation != _generation) return;
    onStart?.call();
    _subscription = open().listen(
      (data) {
        if (generation == _generation) onData(data);
      },
      onError: (Object error) {
        if (generation == _generation) onError?.call(error);
      },
    );
  }

  /// Cancels the subscription for good. Events that arrive later are dropped.
  Future<void> dispose() async {
    _generation++;
    await _subscription?.cancel();
    _subscription = null;
  }
}
