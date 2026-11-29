import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/core/time/stay_range.dart';
import 'package:on_air/features/booking/domain/booking_flow_repository.dart';
import 'package:on_air/features/booking/domain/booking_quote.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/domain/booking_details.dart';
import 'package:on_air/features/bookings/domain/booking_status.dart';
import 'package:uuid/uuid.dart';

import 'helpers/isolation.dart';

/// 008 T011: one guest cannot read or drive another guest's payments
/// (FR-002), repeated taps open one payment session (AC-023), and an action
/// the server did not list is refused when sent by hand (AC-007).
///
/// Guest A needs a confirmed phone and email and at least one booking. Guest B
/// needs a booking with a payment. The last two tests open a real booking on
/// Staging for the seeded property, which expires unpaid.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group(
    'payment isolation',
    () {
      late StagingGuest a;
      late StagingGuest b;

      setUpAll(() async {
        CairoTime.initialize();
        a = await StagingGuest.withPhone(phoneA, otpA);
        b = await StagingGuest.withPhone(phoneB, otpB);
      });

      tearDownAll(() async {
        await a.close();
        await b.close();
      });

      test('A cannot read or pay B’s booking, payment or receipt', () async {
        final theirs = await _bookingWhere(
          b,
          (booking) => booking.payments.isNotEmpty,
          'P4 seed: guest B needs a booking with a payment',
        );
        final paymentId = theirs.payments.first.id;

        // The receipt screen reads the payment lines of this same response.
        await expectLater(
          a.bookings.getBooking(theirs.id),
          failsWith({ErrorCode.notFound}),
        );
        expect(
          await visibleRows(
            a.client.from('payments').select('id').eq('id', paymentId),
          ),
          isEmpty,
        );
        expect(
          await visibleRows(
            a.client.from('payments').select('id').eq('booking_id', theirs.id),
          ),
          isEmpty,
        );
        await expectLater(
          a.flow.startRemainingPayment(
            bookingId: theirs.id,
            attemptKey: const Uuid().v4(),
          ),
          failsWith({ErrorCode.notFound, ErrorCode.actionNotAllowed}),
        );
      });

      test('A cannot start a payment from B’s quote', () async {
        final quote = await _quote(b, daysAhead: 60);

        expect(
          await visibleRows(
            a.client
                .from('booking_quotes')
                .select('id')
                .eq('id', quote.quoteId),
          ),
          isEmpty,
        );
        await expectLater(
          a.flow.startPayment(
            quoteId: quote.quoteId,
            termsHash: quote.termsHash,
            attemptKey: const Uuid().v4(),
          ),
          failsWith({ErrorCode.quoteExpired, ErrorCode.notFound}),
        );
        await expectLater(
          a.rpc('guest_start_booking', {
            'p_quote_id': quote.quoteId,
            'p_terms_hash': quote.termsHash,
            'p_idempotency_key': const Uuid().v4(),
          }),
          raises({'QUOTE_EXPIRED', 'NOT_FOUND'}),
        );
        final row = await b.client
            .from('booking_quotes')
            .select('used_at')
            .eq('id', quote.quoteId)
            .single();
        expect(row['used_at'], isNull, reason: 'B’s quote must stay unused');
      });

      test('five taps with one attempt key open one payment session', () async {
        final quote = await _quote(a, daysAhead: 75);
        final attemptKey = const Uuid().v4();
        Future<PaymentSessionInfo> start(String key) => a.flow.startPayment(
          quoteId: quote.quoteId,
          termsHash: quote.termsHash,
          attemptKey: key,
        );

        // A request that loses the race may fail; it must not open a second
        // session.
        final raced = await Future.wait([
          for (var tap = 0; tap < 5; tap++)
            start(attemptKey).then<PaymentSessionInfo?>(
              (session) => session,
              onError: (Object error) {
                if (error is AppFailure) return null;
                throw StateError('unexpected ${error.runtimeType}');
              },
            ),
        ]);
        final sessions = [...raced.nonNulls, await start(attemptKey)];

        expect({for (final s in sessions) s.bookingId}, hasLength(1));
        expect({for (final s in sessions) s.paymentId}, hasLength(1));
        final booking = await a.bookings.getBooking(sessions.first.bookingId);
        expect(
          booking.payments.where((line) => line.purpose == 'initial'),
          hasLength(1),
        );
        await expectLater(
          start(const Uuid().v4()),
          failsWith({ErrorCode.quoteExpired, ErrorCode.datesUnavailable}),
        );
      });

      test('an action the server did not list is refused', () async {
        final actions = {
          BookingActionCode.confirmCheckin: 'guest_confirm_checkin',
          BookingActionCode.confirmCheckout: 'guest_confirm_checkout',
        };
        final mine = await _bookingWhere(
          a,
          (booking) => actions.keys.any(
            (action) => !booking.availableActions.contains(action.value),
          ),
          'P4 seed: guest A needs a booking',
        );
        final unlisted = actions.entries.firstWhere(
          (entry) => !mine.availableActions.contains(entry.key.value),
        );

        await expectLater(
          a.rpc(unlisted.value, {'p_booking_id': mine.id}),
          raises({
            'ACTION_NOT_ALLOWED',
            'INVALID_BOOKING_STATE',
            'REMAINING_NOT_PAID',
            'CHECKOUT_NOT_CONFIRMED',
          }),
        );
        final after = await a.bookings.getBooking(mine.id);
        expect(after.status, mine.status);
        expect(after.availableActions, mine.availableActions);
      });
    },
    skip: missingDefines({
      ...twoGuestDefines,
      'NODE_API_BASE_URL': nodeApiBaseUrl,
      'SEED_PROPERTY_DEPOSIT_ID': seedPropertyId,
    }),
  );
}

/// A far-off stay on the seeded property, so a rerun rarely collides.
Future<BookingQuote> _quote(
  StagingGuest guest, {
  required int daysAhead,
}) async {
  final from = CairoTime.today().addDays(
    daysAhead + DateTime.now().minute % 12 * 3,
  );
  return guest.flow.quote(
    propertyId: seedPropertyId,
    stay: StayRange(from, from.addDays(2)),
    guests: 1,
    termsHash: (await guest.listings.property(seedPropertyId)).termsVersion,
  );
}

Future<BookingDetails> _bookingWhere(
  StagingGuest guest,
  bool Function(BookingDetails booking) matches,
  String missingSeed,
) async {
  for (final tab in BookingTab.values) {
    for (final summary in (await guest.bookings.listBookings(tab)).items) {
      final booking = await guest.bookings.getBooking(summary.id);
      if (matches(booking)) return booking;
    }
  }
  fail(missingSeed);
}
