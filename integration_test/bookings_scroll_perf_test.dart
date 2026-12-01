import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/features/bookings/presentation/bookings_screen.dart';
import 'package:on_air/features/bookings/presentation/widgets/booking_card.dart';

import '../test/helpers/perf_fixtures.dart';
import '../test/helpers/pump_until_found.dart';
import '../test/helpers/scroll_perf.dart';

/// 008 T048: the frame timeline for scrolling My Bookings with
/// [perfBookingCount] bookings, loaded 20 at a time.
void main() {
  scrollPerfTest(
    'bookings',
    openList: (tester) async {
      final app = await bootSignedInMockApp(tester);
      await seedPerfBookings(app.server);
      app.go(AppRoutes.bookings);
      await pumpUntilFound(tester, find.byType(BookingCard));
      return verticalListIn(BookingsScreen);
    },
  );
}
