import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/logging/diagnostic_events.dart';
import 'package:on_air/core/time/date_only.dart';
import 'package:on_air/core/time/stay_range.dart';
import 'package:on_air/features/booking/presentation/payment_verification_cubit.dart';
import 'package:on_air/features/bookings/data/mock_booking_server.dart';
import 'package:on_air/features/bookings/domain/booking_details.dart';
import 'package:on_air/features/bookings/domain/booking_status.dart';
import 'package:on_air/features/bookings/domain/booking_summary.dart';
import 'package:on_air/features/bookings/domain/bookings_repository.dart';

import '../../../helpers/fake_booking_backend.dart';
import '../../../helpers/recording_crash_reporter.dart';

const _requestId = '7f1d0a52-2c3e-4b1a-9c55-0f2b6d9a1e44';

/// Answers every fetch with an unexpected error that has a reference.
final class _FailingBookings implements BookingsRepository {
  @override
  Future<BookingDetails> getBooking(String bookingId) async =>
      throw const AppFailure(
        ApiError(
          code: ErrorCode.internal,
          messageKey: 'errorUnexpected',
          requestId: _requestId,
        ),
      );

  @override
  Future<BookingsPage> listBookings(BookingTab tab, {String? cursor}) =>
      throw UnimplementedError();
}

void main() {
  late FakeBookingBackend backend;
  late RecordingCrashReporter reporter;

  setUp(() {
    backend = FakeBookingBackend();
    reporter = RecordingCrashReporter();
  });

  tearDown(() => backend.dispose());

  Future<String> booking(MockPaymentResult result) async {
    final quote = await backend.server.quote(
      propertyId: '00000000-0000-4000-8000-00000000001f',
      stay: StayRange(
        DateOnly.parse('2026-11-20'),
        DateOnly.parse('2026-11-23'),
      ),
      guests: 2,
      termsHash: 'mock-terms-1',
    );
    final session = await backend.server.startPayment(
      quoteId: quote.quoteId,
      termsHash: 'mock-terms-1',
      attemptKey: 'attempt-diagnostics'.padRight(36, '0'),
    );
    await backend.server.completePayment(session.bookingId, result);
    return session.bookingId;
  }

  PaymentVerificationCubit build(
    String bookingId, {
    BookingsRepository? bookings,
    List<Duration>? backoff,
  }) => PaymentVerificationCubit(
    bookings: bookings ?? backend.server,
    signals: backend.signals,
    bookingId: bookingId,
    logger: AppLogger(sink: (_) {}),
    crashReporter: reporter,
    backoff: backoff,
  );

  test('entering verification reports the return', () async {
    final bookingId = await booking(MockPaymentResult.silent);
    final cubit = build(bookingId)..start();

    expect(reporter.diagnostics, [
      (
        event: DiagnosticEvent.paymentReturnReceived,
        bookingId: bookingId,
        requestId: null,
      ),
    ]);
    await cubit.close();
  });

  test('a server confirmation reports the payment verified', () async {
    final bookingId = await booking(MockPaymentResult.success);
    final cubit = build(bookingId)..start();
    await cubit.stream.firstWhere((state) => state is VerifyResolved);

    expect(reporter.events, [
      DiagnosticEvent.paymentReturnReceived,
      DiagnosticEvent.paymentVerified,
    ]);
    expect(reporter.diagnostics.last.bookingId, bookingId);
    await cubit.close();
  });

  test('a failed payment is not reported as verified', () async {
    final bookingId = await booking(MockPaymentResult.failure);
    final cubit = build(bookingId)..start();
    await cubit.stream.firstWhere((state) => state is VerifyResolved);

    expect(reporter.events, [DiagnosticEvent.paymentReturnReceived]);
    await cubit.close();
  });

  test('the timeout reports the booking and the last reference', () {
    fakeAsync((async) {
      const bookingId = 'b0000000-0000-4000-8000-000000000001';
      final cubit = build(
        bookingId,
        bookings: _FailingBookings(),
        backoff: const [Duration(seconds: 2)],
      )..start();
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 2))
        ..flushMicrotasks();

      expect(cubit.state, isA<VerifyTimeout>());
      expect(reporter.diagnostics.last, (
        event: DiagnosticEvent.paymentVerificationTimeout,
        bookingId: bookingId,
        requestId: _requestId,
      ));
      expect(
        reporter.events.where(
          (event) => event == DiagnosticEvent.paymentVerificationTimeout,
        ),
        hasLength(1),
      );
      unawaited(cubit.close());
    });
  });
}
