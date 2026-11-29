import 'package:flutter_test/flutter_test.dart';

import '../../helpers/favorites_journey.dart';

/// Host run of the T007 journey, so CI covers it without a device.
void main() {
  testWidgets(
    'an unpublished favorite shows dimmed and can be removed',
    runFavoriteUnavailableJourney,
  );
}
