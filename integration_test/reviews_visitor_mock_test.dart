import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/reviews_visitor_journey.dart';

/// T029 (US3) on a device: signed out, open `/property/:id/reviews` and page
/// to the last approved review.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    "a visitor reads and pages an apartment's approved reviews",
    runVisitorReviewsJourney,
  );
}
