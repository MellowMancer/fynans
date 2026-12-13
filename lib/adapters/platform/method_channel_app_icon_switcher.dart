import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:fynans/ports/app_icon_switcher.dart';

/// Switches the launcher icon through `MainActivity` on Android.
class MethodChannelAppIconSwitcher implements AppIconSwitcher {
  const MethodChannelAppIconSwitcher();

  static const _channel = MethodChannel('fynans/app_icon');

  @override
  Future<void> use(String icon) async {
    try {
      await _channel.invokeMethod<void>('setIcon', icon);
    } on PlatformException catch (error) {
      // The icon is cosmetic: keep the old one, and leave a trace in the log.
      debugPrint('The launcher icon did not change: ${error.message}');
    }
  }
}
