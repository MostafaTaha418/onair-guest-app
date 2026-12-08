import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract interface class SecureScreenControl {
  Future<void> setSecure({required bool enabled});
}

final class SecureScreen implements SecureScreenControl {
  /// [debugBypass] defaults to `--dart-define=DISABLE_SECURE_SCREEN=true`.
  /// It only takes effect in debug builds (`kDebugMode`), so profile and
  /// release builds always keep `FLAG_SECURE` on the OTP/password screens.
  const SecureScreen({
    this.debugBypass = const bool.fromEnvironment('DISABLE_SECURE_SCREEN'),
    this.isDebug = kDebugMode,
  });

  final bool debugBypass;
  final bool isDebug;

  static const _channel = MethodChannel('on_air/secure_screen');

  @override
  Future<void> setSecure({required bool enabled}) async {
    // The bypass only stops enabling; clearing the flag is always allowed.
    if (enabled && debugBypass && isDebug) return;
    try {
      await _channel.invokeMethod<void>('setSecure', {'enabled': enabled});
    } on MissingPluginException {
      // Widget/unit tests do not install the native channel.
    }
  }
}
