import 'package:flutter_test/flutter_test.dart';

import '../../helpers/g5_quickstart_journey.dart';

/// The host run of `integration_test/g5_quickstart_mock_test.dart` (T032).
void main() {
  testWidgets(
    'review notifications show each moderation result',
    runReviewModerationJourney,
  );
  testWidgets(
    'favorites saved from every surface agree',
    runFavoriteSurfacesJourney,
  );
}
