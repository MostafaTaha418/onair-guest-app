import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/review_journey.dart';

/// T014 (US2) on a device: checked-out booking → 4 stars, no comment →
/// «قيد المراجعة»; every other attempt is refused.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a checked-out stay is rated once and shows its status',
    runReviewJourney,
  );
}
