import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/favorites_journey.dart';

/// T007 (US1) on a device: favorite → unpublish (mock) → dimmed
/// «غير متاحة حاليًا» → remove.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'an unpublished favorite shows dimmed and can be removed',
    runFavoriteUnavailableJourney,
  );
}
