import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/bootstrap.dart';
import 'package:on_air/core/env/env_config.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_crashlytics_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCrashlyticsClient client;
  late List<String> logged;
  late FlutterExceptionHandler? flutterHandler;
  late ErrorCallback? platformHandler;
  late DebugPrintCallback printer;

  setUp(() {
    client = FakeCrashlyticsClient();
    logged = [];
    flutterHandler = FlutterError.onError;
    platformHandler = PlatformDispatcher.instance.onError;
    // FlutterError.presentError dumps the thrown test errors.
    printer = debugPrint;
    debugPrint = (_, {wrapWidth}) {};
  });

  tearDown(() {
    ErrorMapper.reporter = const NoopCrashReporter();
    FlutterError.onError = flutterHandler;
    PlatformDispatcher.instance.onError = platformHandler;
    debugPrint = printer;
  });

  Future<CrashReporter> start({BackendMode mode = BackendMode.remote}) =>
      startCrashReporting(
        backendMode: mode,
        flavor: 'staging',
        store: const AppSettingsStore(),
        logger: AppLogger(sink: logged.add),
        client: () => client,
      );

  Future<void> throwBothWays() async {
    FlutterError.onError!(
      FlutterErrorDetails(
        exception: StateError('widget'),
        stack: StackTrace.current,
      ),
    );
    final handled = PlatformDispatcher.instance.onError!(
      StateError('async'),
      StackTrace.current,
    );
    expect(handled, isTrue);
    await pumpEventQueue();
  }

  test('an opted-out guest sends nothing, before or after an error', () async {
    SharedPreferences.setMockInitialValues({'crash_reports_enabled': false});

    await start();
    await pumpEventQueue();
    expect(client.sends, isEmpty);
    expect(client.collection, [false]);

    await throwBothWays();

    expect(client.sends, isEmpty);
    expect(client.collection, [false]);
    expect(logged.join(), contains('widget'));
    expect(logged.join(), contains('async'));
  });

  test('unexpected server errors reach the same reporter', () async {
    SharedPreferences.setMockInitialValues({});
    final reporter = await start();
    await pumpEventQueue();
    client.reset();

    ErrorMapper.fromCode('INTERNAL');
    await pumpEventQueue();

    expect(ErrorMapper.reporter, same(reporter));
    expect(client.errors.single.fatal, isFalse);
  });

  test('by default uncaught errors are fatal reports', () async {
    SharedPreferences.setMockInitialValues({});

    await start();
    await throwBothWays();

    expect(client.collection, [true]);
    // Each report clears the IDs an earlier one may have left.
    const noIds = [('booking_id', ''), ('request_id', '')];
    expect(client.keys, [('flavor', 'staging'), ...noIds, ...noIds]);
    expect(client.errors.map((error) => error.fatal), [true, true]);
    expect(client.errors.first.text, contains('widget'));
    expect(client.errors.last.text, contains('async'));
    expect(logged, hasLength(2));
  });

  test('a release log never carries the raw error message', () async {
    SharedPreferences.setMockInitialValues({'crash_reports_enabled': false});
    final presented = <FlutterErrorDetails>[];
    final present = FlutterError.presentError;
    FlutterError.presentError = presented.add;
    addTearDown(() => FlutterError.presentError = present);
    await startCrashReporting(
      backendMode: BackendMode.remote,
      flavor: 'staging',
      store: const AppSettingsStore(),
      logger: AppLogger(release: true, sink: logged.add),
      client: () => client,
      release: true,
    );
    final error = StateError(
      "'Mona Adel' +201001234567 guest@example.com /search/results?q=zamalek",
    );

    FlutterError.onError!(
      FlutterErrorDetails(exception: error, stack: StackTrace.current),
    );
    PlatformDispatcher.instance.onError!(error, StackTrace.current);

    expect(logged, hasLength(2));
    for (final secret in [
      'Mona',
      '01001234567',
      'guest@example.com',
      'zamalek',
    ]) {
      expect(logged.join(), isNot(contains(secret)), reason: secret);
    }
    expect(presented, isEmpty);
  });

  test('an unreadable preference leaves reporting off', () async {
    await startCrashReporting(
      backendMode: BackendMode.remote,
      flavor: 'staging',
      store: AppSettingsStore(
        preferences: () async => throw StateError('storage'),
      ),
      logger: AppLogger(sink: logged.add),
      client: () => client,
    );
    await throwBothWays();

    expect(client.calls, isEmpty);
  });

  test('mock mode never creates the client', () async {
    final reporter = await startCrashReporting(
      backendMode: BackendMode.mock,
      flavor: 'staging',
      store: const AppSettingsStore(),
      logger: AppLogger(sink: logged.add),
      client: () => fail('mock mode must not reach Crashlytics'),
    );
    await throwBothWays();

    expect(reporter, isA<NoopCrashReporter>());
    expect(logged, hasLength(2));
  });
}
