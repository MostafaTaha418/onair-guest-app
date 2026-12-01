import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/features/property/presentation/reviews_screen.dart';
import 'package:on_air/features/property/presentation/widgets/property_reviews_section.dart';

import '../test/helpers/perf_fixtures.dart';
import '../test/helpers/pump_until_found.dart';
import '../test/helpers/scroll_perf.dart';

/// 008 T048: the frame timeline for scrolling an apartment's reviews with
/// [perfReviewCount] approved reviews, loaded 20 at a time.
void main() {
  scrollPerfTest(
    'reviews',
    openList: (tester) async {
      final app = await bootSignedInMockApp(tester, listings: perfListings());
      app.go(AppRoutes.propertyReviews(perfReviewedPropertyId));
      await pumpUntilFound(tester, find.byType(ReviewTile));
      return verticalListIn(ReviewsScreen);
    },
  );
}
