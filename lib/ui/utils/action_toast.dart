import 'package:flutter/material.dart';

/// Runs [action], then shows the outcome as a toast through [messenger]:
/// [done] if it worked (no toast if null), [failed] if it threw. The error
/// text is not shown, because it can contain SQL and personal data. Returns
/// true if the action worked.
///
/// Read [messenger] before any `await`, so that the toast still shows if
/// the screen that started the action has gone.
Future<bool> runWithToast(
  ScaffoldMessengerState messenger,
  Future<void> Function() action, {
  String? done,
  required String failed,
}) async {
  try {
    await action();
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
    return false;
  }
  if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
  return true;
}
