import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/design_system/components/property_card.dart';
import 'package:on_air/features/favorites/presentation/favorites_screen.dart';

import '../test/helpers/perf_fixtures.dart';
import '../test/helpers/pump_until_found.dart';
import '../test/helpers/scroll_perf.dart';

/// 008 T048: the frame timeline for scrolling [perfFavoriteCount] saved
/// apartments.
void main() {
  scrollPerfTest(
    'favorites',
    openList: (tester) async {
      final app = await bootSignedInMockApp(
        tester,
        listings: perfListings(),
        favorites: PerfFavoritesRepository(),
      );
      app.go(AppRoutes.favorites);
      await pumpUntilFound(tester, find.byType(PropertyCard));
      return verticalListIn(FavoritesScreen);
    },
  );
}
