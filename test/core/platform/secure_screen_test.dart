import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/platform/secure_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('on_air/secure_screen');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('enables the secure flag by default', () async {
    await const SecureScreen().setSecure(enabled: true);
    expect(calls.single.arguments, {'enabled': true});
  });

  test('debug bypass skips enabling in a debug build', () async {
    await const SecureScreen(debugBypass: true).setSecure(enabled: true);
    expect(calls, isEmpty);
  });

  test('bypass is ignored outside debug builds', () async {
    await const SecureScreen(
      debugBypass: true,
      isDebug: false,
    ).setSecure(enabled: true);
    expect(calls.single.arguments, {'enabled': true});
  });

  test('clearing the flag is always forwarded', () async {
    await const SecureScreen(debugBypass: true).setSecure(enabled: false);
    expect(calls.single.arguments, {'enabled': false});
  });
}
