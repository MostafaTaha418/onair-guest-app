import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/logging/crashlytics_crash_reporter.dart';
import 'package:on_air/core/logging/diagnostic_events.dart';

import '../../helpers/fake_crashlytics_client.dart';

/// Pins contracts/crash-reporting.md: what may leave the device.
void main() {
  const bookingId = '3f2b8c1a-9d4e-4f6a-8b2c-1e5d7a9c0b3f';
  const requestId = 'b7c1e2d4-5a6f-4b8c-9d0e-1f2a3b4c5d6e';
  const jwt =
      'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.dozjgNryP4J3jVmNHl0w5';

  late FakeCrashlyticsClient client;
  late CrashlyticsCrashReporter reporter;

  setUp(() async {
    client = FakeCrashlyticsClient();
    reporter = CrashlyticsCrashReporter(client: client, flavor: 'staging');
    await reporter.setEnabled(true);
    client.reset();
  });

  Future<String> recorded(Object error) async {
    reporter.record(error, StackTrace.current);
    await pumpEventQueue();
    return client.errors.last.text;
  }

  group('messages', () {
    test('phone, email, token and quoted name never arrive', () async {
      final text = await recorded(
        StateError(
          'guest +201001234567 guest@example.com $jwt "Mona Adel" '
          "'Omar Said'",
        ),
      );

      expect(text, startsWith('StateError: '));
      expect(text, isNot(contains('+201001234567')));
      expect(text, isNot(contains('guest@example.com')));
      expect(text, isNot(contains('eyJhbGci')));
      expect(text, isNot(contains('Mona')));
      expect(text, isNot(contains('Omar')));
      expect(text, contains('[text]'));
      expect(text, contains('[phone]'));
      expect(text, contains('[email]'));
      expect(text, contains('[token]'));
    });

    test('every Egyptian phone spelling is redacted', () async {
      for (final phone in [
        '01001234567',
        '+201001234567',
        '201001234567',
        '00201001234567',
      ]) {
        final text = await recorded(StateError('call $phone now'));
        expect(text, contains('call [phone] now'), reason: phone);
      }
    });

    test('an apostrophe does not expose the quoted text after it', () async {
      final text = await recorded(
        StateError("Can't load 'Mona Adel' for the guest's trip"),
      );

      expect(text, isNot(contains('Mona')));
      expect(text, contains("Can't load [text]"));
      expect(text, contains("guest's trip"));
    });

    test('escaped, typographic and unclosed quotes are hidden', () async {
      for (final message in [
        r'body {"note":"he said \"Mona\" twice"}',
        'review “Mona Adel” rejected',
        'review «منى عادل» rejected',
        'review ‘Mona Adel’ rejected',
        'review "Mona Adel and the message was cut',
        "review 'Mona Adel and the message was cut",
      ]) {
        final text = await recorded(StateError(message));
        expect(text, isNot(contains('Mona')), reason: message);
        expect(text, isNot(contains('منى')), reason: message);
      }
    });

    test('URL queries and fragments are removed', () async {
      final text = await recorded(
        StateError(
          'GET https://files.example.com/a.jpg?X-Amz-Signature=abc123 '
          'then /search/results?q=zamalek then app://cb#access_token=xyz',
        ),
      );

      expect(text, contains('https://files.example.com/a.jpg?[query]'));
      expect(text, isNot(contains('abc123')));
      expect(text, isNot(contains('zamalek')));
      expect(text, isNot(contains('xyz')));
    });

    test('a FormatException never carries its source text', () async {
      final text = await recorded(
        const FormatException('Unexpected character', 'Mona Adel, Zamalek', 0),
      );

      expect(text, contains('Unexpected character'));
      expect(text, isNot(contains('Mona')));
    });

    test('the whole report is cut to 300 characters', () async {
      final text = await recorded(StateError('x' * 2048));

      expect(text.length, lessThanOrEqualTo(300));
    });

    test('an error whose toString throws is still reported', () async {
      final text = await recorded(_Unprintable());

      expect(text, '_Unprintable: [unprintable]');
    });

    test('the stack trace and the fatal flag pass through', () async {
      final stack = StackTrace.current;
      reporter
        ..record(StateError('boom'), stack, fatal: true)
        ..record(StateError('handled'), stack);
      await pumpEventQueue();

      expect(client.errors.first.stack, same(stack));
      expect(client.errors.first.fatal, isTrue);
      expect(client.errors.last.fatal, isFalse);
    });

    test('a failing client never throws back to the caller', () async {
      final failing = CrashlyticsCrashReporter(
        client: FakeCrashlyticsClient(failSends: true),
        flavor: 'staging',
      );
      await failing.setEnabled(true);

      failing
        ..record(StateError('boom'), StackTrace.current, fatal: true)
        ..recordDiagnostic(DiagnosticEvent.paymentVerificationTimeout);
      await pumpEventQueue();
    });
  });

  test('no code in the app sets a user identifier', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            file.readAsStringSync().contains('setUserIdentifier'))
          file.path,
    ];

    expect(offenders, isEmpty);
  });

  group('custom keys', () {
    test('enabling sets the flavor key', () async {
      await reporter.setEnabled(true);

      expect(client.keys, [('flavor', 'staging')]);
    });

    test('keys outside the allow-list are dropped', () async {
      await reporter.setKey('phone', '01001234567');
      await reporter.setKey('guest_name', 'Mona');

      expect(client.calls, isEmpty);
    });

    test('allowed keys are sent', () async {
      await reporter.setKey('request_id', requestId);
      await reporter.setKey('booking_id', bookingId);
      await reporter.setKey('route', '/bookings/:id');

      expect(client.keys, [
        ('request_id', requestId),
        ('booking_id', bookingId),
        ('route', '/bookings/:id'),
      ]);
    });

    test('a booking_id that is not a UUID v4 is dropped', () async {
      for (final value in [
        'booking-1',
        '3f2b8c1a-9d4e-1f6a-8b2c-1e5d7a9c0b3f',
        '$bookingId extra',
        '',
      ]) {
        await reporter.setKey('booking_id', value);
      }

      expect(client.calls, isEmpty);
    });

    test('a request_id holding free text or a phone is dropped', () async {
      for (final value in [
        'Mona Adel',
        '01001234567',
        'guest@example.com',
        'a' * 65,
      ]) {
        await reporter.setKey('request_id', value);
      }

      expect(client.calls, isEmpty);
    });

    test('route keeps only a template', () async {
      for (final value in [
        '/bookings/$bookingId',
        '/search/results?q=zamalek',
        '/property/42',
        'bookings/:id',
        'https://on-air.website/bookings/:id',
      ]) {
        await reporter.setKey('route', value);
      }
      await reporter.setKey('route', '/support/:id/new-case');

      expect(client.keys, [('route', '/support/:id/new-case')]);
    });
  });

  group('diagnostics', () {
    test('a breadcrumb is the wire name plus the allowed IDs', () async {
      reporter
        ..recordDiagnostic(
          DiagnosticEvent.paymentStarted,
          bookingId: bookingId,
          requestId: requestId,
        )
        ..recordDiagnostic(DiagnosticEvent.paymentReturnReceived);
      await pumpEventQueue();

      expect(client.breadcrumbs, [
        'payment_started booking_id=$bookingId request_id=$requestId',
        'payment_return_received',
      ]);
      expect(client.errors, isEmpty);
    });

    test('IDs that fail validation are dropped from a breadcrumb', () async {
      reporter.recordDiagnostic(
        DiagnosticEvent.bookingCancelRequested,
        bookingId: 'Mona Adel',
        requestId: 'call 01001234567',
      );
      await pumpEventQueue();

      expect(client.breadcrumbs, ['booking_cancel_requested']);
    });

    test('a verification timeout is also a non-fatal with its IDs', () async {
      reporter.recordDiagnostic(
        DiagnosticEvent.paymentVerificationTimeout,
        bookingId: bookingId,
        requestId: requestId,
      );
      await pumpEventQueue();

      expect(client.breadcrumbs.single, contains(bookingId));
      expect(client.keys, [
        ('booking_id', bookingId),
        ('request_id', requestId),
      ]);
      expect(client.errors.single.fatal, isFalse);
      expect(client.errors.single.text, contains('PaymentVerificationTimeout'));
      expect(
        client.calls.last,
        'recordError',
        reason: 'the keys must be set before the report',
      );
    });

    test('a timeout without IDs clears the previous ones', () async {
      reporter.recordDiagnostic(DiagnosticEvent.paymentVerificationTimeout);
      await pumpEventQueue();

      expect(client.keys, [('booking_id', ''), ('request_id', '')]);
    });
  });

  test('a later report never keeps an earlier report’s IDs', () async {
    reporter.recordDiagnostic(
      DiagnosticEvent.paymentVerificationTimeout,
      bookingId: bookingId,
      requestId: requestId,
    );
    await pumpEventQueue();
    client.reset();

    reporter.record(StateError('boom'), StackTrace.current, fatal: true);
    await pumpEventQueue();

    expect(client.keys, [('booking_id', ''), ('request_id', '')]);
    expect(
      client.calls.last,
      'recordError',
      reason: 'the keys must be cleared before the report',
    );
  });

  group('switch', () {
    test('nothing is sent before the preference is applied', () async {
      final fresh = CrashlyticsCrashReporter(client: client, flavor: 'staging')
        ..record(StateError('boom'), StackTrace.current, fatal: true)
        ..recordDiagnostic(DiagnosticEvent.paymentVerificationTimeout);
      await fresh.setKey('route', '/bookings/:id');
      await pumpEventQueue();

      expect(client.calls, isEmpty);
    });

    test('off stops collection, deletes once and sends nothing', () async {
      await reporter.setEnabled(false);

      expect(client.collection, [false]);
      expect(
        client.calls.where((call) => call == 'deleteUnsentReports'),
        hasLength(1),
      );

      client.reset();
      reporter
        ..record(StateError('boom'), StackTrace.current, fatal: true)
        ..recordDiagnostic(
          DiagnosticEvent.paymentVerificationTimeout,
          bookingId: bookingId,
        );
      await reporter.setKey('booking_id', bookingId);
      await pumpEventQueue();

      expect(client.calls, isEmpty);
    });

    test('turning off drops a report that is still in flight', () async {
      reporter.recordDiagnostic(DiagnosticEvent.paymentVerificationTimeout);
      await reporter.setEnabled(false);
      await pumpEventQueue();

      expect(client.errors, isEmpty);
    });

    test('on again resumes collection', () async {
      await reporter.setEnabled(false);
      await reporter.setEnabled(true);
      client.reset();

      reporter.record(StateError('boom'), StackTrace.current);
      await pumpEventQueue();

      expect(client.errors, hasLength(1));
    });
  });
}

final class _Unprintable {
  @override
  String toString() => throw StateError('no');
}
