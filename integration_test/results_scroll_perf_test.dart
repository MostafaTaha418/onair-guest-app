import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/design_system/components/property_card.dart';
import 'package:on_air/features/search/presentation/results_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../test/helpers/mock_app.dart';
import '../test/helpers/pump_until_found.dart';
import '../test/helpers/scroll_perf.dart';

/// T105: the frame timeline for scrolling the results list over the mock
/// fixtures (124 published apartments).
///
/// Run from the host with `flutter drive` — see docs/perf/g6-results.md for
/// the command and the result record.
void main() {
  scrollPerfTest(
    'results',
    openList: (tester) async {
      await bootMockApp(tester);
      final l10n = lookupAppLocalizations(const Locale('ar'));

      // Open the results for «all published apartments» (no criteria).
      await tester.tap(find.byKey(const ValueKey('home-search-box')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.searchAction));
      await pumpUntilFound(tester, find.byType(PropertyCard));
      return verticalListIn(ResultsScreen);
    },
  );
}
