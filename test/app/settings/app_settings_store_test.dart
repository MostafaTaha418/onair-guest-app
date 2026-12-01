import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/core/config/mock_backend.dart';
import 'package:on_air/core/push/push_token_source.dart';
import 'package:on_air/features/account_gate/application/sign_out_service.dart';
import 'package:on_air/features/account_gate/data/mock_device_repository.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const store = AppSettingsStore();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('crash reports are on by default', () async {
    expect((await store.read()).crashReportsEnabled, isTrue);
  });

  test('the crash report preference round-trips', () async {
    await store.writeCrashReportsEnabled(false);
    expect((await store.read()).crashReportsEnabled, isFalse);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('crash_reports_enabled'), isFalse);

    await store.writeCrashReportsEnabled(true);
    expect((await store.read()).crashReportsEnabled, isTrue);
  });

  test('an opt-out survives sign-out (a device preference)', () async {
    SharedPreferences.setMockInitialValues({'personal': 'x'});
    await store.writeCrashReportsEnabled(false);
    final service = SignOutService(
      devices: MockDeviceTokenRepository(),
      auth: MockAuthRepository(),
      pushTokens: const NoopPushTokenSource(),
      caches: const AppConfigCacheCleaner(MockAppConfigSource()),
      preferences: const SharedPreferencesCleaner(),
    );

    await service.signOut();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('personal'), isNull);
    expect((await store.read()).crashReportsEnabled, isFalse);
  });
}
