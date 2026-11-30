import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/core/errors/unexpected_api_error.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/core/logging/crashlytics_crash_reporter.dart';

import '../../helpers/fake_crashlytics_client.dart';
import '../../helpers/recording_crash_reporter.dart';

const _requestId = '7f1d0a52-2c3e-4b1a-9c55-0f2b6d9a1e44';

void main() {
  late RecordingCrashReporter reporter;

  setUp(() {
    reporter = RecordingCrashReporter();
    ErrorMapper.reporter = reporter;
  });

  tearDown(() => ErrorMapper.reporter = const NoopCrashReporter());

  test('an unexpected error is recorded once with its reference', () {
    ErrorMapper.fromCode('INTERNAL', requestId: _requestId);

    final error = reporter.errors.single as UnexpectedApiError;
    expect(error.requestId, _requestId);
    expect('$error', 'unexpected server error INTERNAL');
  });

  test('a code the app does not know is recorded', () {
    ErrorMapper.fromCode('SOMETHING_NEW');

    expect(
      '${reporter.errors.single}',
      'unexpected server error SOMETHING_NEW',
    );
  });

  test('text in the place of a code is never reported', () {
    ErrorMapper.fromCode('guest@example.com could not book');
    ErrorMapper.fromCode('null');

    expect(
      reporter.errors.map((error) => '$error'),
      everyElement('unexpected server error UNKNOWN'),
    );
  });

  test('expected domain codes are never reported', () {
    for (final code in [
      'VALIDATION_FAILED',
      'PHONE_NOT_VERIFIED',
      'NOT_FOUND',
      'RATE_LIMITED',
      'DATES_UNAVAILABLE',
      'UNAUTHENTICATED',
      'CONFLICT',
    ]) {
      ErrorMapper.fromCode(code, requestId: _requestId);
    }
    ErrorMapper.noResponse();

    expect(reporter.errors, isEmpty);
  });

  test('Crashlytics receives the reference as a key, never text', () async {
    final client = FakeCrashlyticsClient();
    final crashlytics = CrashlyticsCrashReporter(
      client: client,
      flavor: 'staging',
    );
    await crashlytics.setEnabled(true);
    client.reset();
    ErrorMapper.reporter = crashlytics;

    ErrorMapper.fromCode('INTERNAL', requestId: _requestId);
    await pumpEventQueue();

    expect(client.keys, [('booking_id', ''), ('request_id', _requestId)]);
    expect(client.errors.single.fatal, isFalse);
    expect(client.errors.single.text, contains('unexpected server error'));
    expect(client.calls.last, 'recordError');
  });

  test('a reference that is not an ID is dropped', () async {
    final client = FakeCrashlyticsClient();
    final crashlytics = CrashlyticsCrashReporter(
      client: client,
      flavor: 'staging',
    );
    await crashlytics.setEnabled(true);
    client.reset();
    ErrorMapper.reporter = crashlytics;

    ErrorMapper.fromCode('INTERNAL', requestId: 'call +201001234567');
    await pumpEventQueue();

    expect(client.keys, [('booking_id', ''), ('request_id', '')]);
    expect(client.everything, isNot(contains('201001234567')));
  });

  test('an opted-out guest sends nothing', () async {
    final client = FakeCrashlyticsClient();
    final crashlytics = CrashlyticsCrashReporter(
      client: client,
      flavor: 'staging',
    );
    await crashlytics.setEnabled(false);
    ErrorMapper.reporter = crashlytics;

    ErrorMapper.fromCode('INTERNAL', requestId: _requestId);
    await pumpEventQueue();

    expect(client.sends, isEmpty);
  });
}
