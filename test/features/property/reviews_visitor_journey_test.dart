import 'package:flutter_test/flutter_test.dart';

import '../../helpers/reviews_visitor_journey.dart';

/// Host run of the T029 journey, so CI covers it without a device.
void main() {
  testWidgets(
    "a visitor reads and pages an apartment's approved reviews",
    runVisitorReviewsJourney,
  );
}
