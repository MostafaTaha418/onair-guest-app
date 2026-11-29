import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/g5_quickstart_journey.dart';

/// T032 on a device: the rest of `quickstart.md` scenarios A and B.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'review notifications show each moderation result',
    runReviewModerationJourney,
  );
  testWidgets(
    'favorites saved from every surface agree',
    runFavoriteSurfacesJourney,
  );
}
