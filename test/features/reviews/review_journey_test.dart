import 'package:flutter_test/flutter_test.dart';

import '../../helpers/review_journey.dart';

/// Host run of the T014 journey, so CI covers it without a device.
void main() {
  testWidgets(
    'a checked-out stay is rated once and shows its status',
    runReviewJourney,
  );
}
