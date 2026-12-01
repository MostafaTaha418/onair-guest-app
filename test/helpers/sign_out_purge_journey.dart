import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/bootstrap.dart';
import 'package:on_air/core/cache/json_file_cache.dart';
import 'package:on_air/core/config/mock_backend.dart';
import 'package:on_air/core/files/file_url_cache.dart';
import 'package:on_air/core/files/private_file_store.dart';
import 'package:on_air/core/push/push_token_source.dart';
import 'package:on_air/core/realtime/notification_signal.dart';
import 'package:on_air/core/storage/secure_store.dart';
import 'package:on_air/features/account_gate/application/sign_out_service.dart';
import 'package:on_air/features/account_gate/data/device_repository.dart';
import 'package:on_air/features/account_gate/data/mock_device_repository.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/booking/data/payment_attempt_store.dart';
import 'package:on_air/features/bookings/data/arrival_instructions_store.dart';
import 'package:on_air/features/bookings/data/bookings_cache.dart';
import 'package:on_air/features/stay/data/action_attempt_store.dart';
import 'package:on_air/features/stay/domain/stay_repository.dart';
import 'package:on_air/features/stay/domain/stay_results.dart';

const _pushToken = 'sign-out-journey-token';

/// 008 T024 (FR-008): signs out and purges with the app's own composition, then
/// checks that nothing personal is left in [secureStore] or [cacheDirectory].
/// Host tests pass fakes; the device test passes the real stores.
Future<void> expectSignOutLeavesNothingPersonal({
  required SecureStore secureStore,
  required Directory cacheDirectory,
}) async {
  final file = File(
    '${cacheDirectory.path}${Platform.pathSeparator}bookings_cache.json',
  );
  final cacheFile = JsonFileCache(
    directory: cacheDirectory,
    fileName: 'bookings_cache.json',
    schema: 1,
  );
  await cacheFile.write({'tabs': <String, dynamic>{}});
  const personalKeys = [
    PaymentAttemptStore.key,
    '${ArrivalInstructionsStore.prefix}booking-1',
    '${ActionAttemptStore.prefix}cancel.booking-1',
  ];
  for (final key in personalKeys) {
    await secureStore.write(key, 'personal');
  }
  // The abuse key of the device must outlive the session.
  const deviceKey = 'sign-out-journey.device';
  await secureStore.write(deviceKey, 'device');
  addTearDown(() => secureStore.delete(deviceKey));

  final signals = ControllableNotificationSignalSource();
  await signals.start('guest');
  final received = <NotificationSignal>[];
  final subscription = signals.signals.listen(received.add);
  addTearDown(subscription.cancel);
  final files = _Files();
  final fileUrls = FileUrlCache(files);
  await fileUrls.urlFor('attachment');
  final privateDirectory = Directory(
    '${cacheDirectory.path}${Platform.pathSeparator}private_files',
  );
  final privateFiles = PrivateFileStore(
    urls: fileUrls,
    directory: () async => privateDirectory,
  );
  await privateFiles.keep('attachment', file.path);

  final devices = MockDeviceTokenRepository();
  await devices.registerDeviceToken(
    token: _pushToken,
    platform: DevicePlatform.android,
    locale: 'ar',
  );
  expect(devices.registeredTokens, contains(_pushToken));
  expect(file.existsSync(), isTrue);
  expect(privateDirectory.listSync(), hasLength(1));

  await SignOutService(
    devices: devices,
    auth: MockAuthRepository(),
    pushTokens: const _PushTokens(),
    caches: const AppConfigCacheCleaner(MockAppConfigSource()),
    preferences: const SharedPreferencesCleaner(),
  ).signOut();
  await personalDataPurge(
    bookingsCache: BookingsCache(cacheFile),
    paymentAttempts: PaymentAttemptStore(secureStore),
    arrivalInstructions: ArrivalInstructionsStore(secureStore),
    actionAttempts: ActionAttemptStore(secureStore),
    signals: signals,
    fileUrls: fileUrls,
    privateFiles: privateFiles,
  ).resetPersonalData();

  expect(devices.registeredTokens, isEmpty, reason: 'the device row');
  expect(file.existsSync(), isFalse, reason: 'the bookings cache');
  expect(
    privateDirectory.existsSync(),
    isFalse,
    reason: 'the private files',
  );
  for (final key in personalKeys) {
    expect(await secureStore.read(key), isNull, reason: key);
  }
  expect(await secureStore.read(deviceKey), 'device');
  signals.emit(
    const NotificationSignal(
      id: 'notification',
      typeKey: 'booking.confirmed',
      entityType: 'booking',
      entityId: 'booking-1',
    ),
  );
  await pumpEventQueue();
  expect(received, isEmpty, reason: 'the notification signal is stopped');
  await fileUrls.urlFor('attachment');
  expect(files.requests, 2, reason: 'no signed URL is kept');
}

final class _PushTokens implements PushTokenSource {
  const _PushTokens();

  @override
  Future<String?> currentToken() async => _pushToken;

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();
}

final class _Files implements StayRepository {
  int requests = 0;

  @override
  Future<FileUrl> fileUrl(String attachmentId) async {
    requests++;
    return FileUrl(
      url: Uri.parse('https://files.example.invalid/a'),
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
