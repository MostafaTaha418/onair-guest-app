import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/features/bookings/domain/booking_status.dart';

import 'helpers/isolation.dart';

/// T104: one guest never sees another guest's booking (SC-007, AC-007). A
/// foreign id gives the same neutral NOT_FOUND as a missing one, and no tab
/// lists it.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a foreign booking is invisible to another guest',
    () async {
      final a = await StagingGuest.signIn(guestA);
      final b = await StagingGuest.signIn(guestB);
      addTearDown(() async {
        await a.close();
        await b.close();
      });
      String? foreignId;
      for (final tab in BookingTab.values) {
        foreignId ??= (await b.bookings.listBookings(
          tab,
        )).items.firstOrNull?.id;
      }
      expect(foreignId, isNotNull, reason: 'P4 seed: guest B needs a booking');

      // AC-007: the same NOT_FOUND as a missing booking.
      await expectLater(
        a.bookings.getBooking(foreignId!),
        failsWith({ErrorCode.notFound}),
      );
      expect(
        await visibleRows(
          a.client.from('bookings').select('id').eq('id', foreignId),
        ),
        isEmpty,
      );

      // SC-007: no tab lists it.
      for (final tab in BookingTab.values) {
        final page = await a.bookings.listBookings(tab);
        expect(
          page.items.where((booking) => booking.id == foreignId),
          isEmpty,
          reason: 'tab ${tab.wire} leaked a foreign booking',
        );
      }
    },
    skip: missingDefines(twoGuestDefines),
  );
}
