import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/design_system/components/property_card.dart';
import 'package:on_air/design_system/components/unavailable_property_card.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/favorites/presentation/favorites_screen.dart';
import 'package:on_air/features/listings/data/mock_listings_repository.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import 'mock_app.dart';
import 'pump_until_found.dart';

/// T007 (US1): save an apartment, unpublish it on the mock server, see it
/// dimmed, and remove it. Shared by the host widget test and the
/// `integration_test/favorites_unavailable_mock_test.dart` device run.
Future<void> runFavoriteUnavailableJourney(WidgetTester tester) async {
  final l10n = lookupAppLocalizations(const Locale('ar'));
  pinHostTestView(tester, physicalSize: const Size(800, 1400));
  await bootMockApp(tester);

  final home = find.byKey(const ValueKey('home-search-box'));
  GoRouter.of(tester.element(home)).go(AppRoutes.login);
  await tester.pumpAndSettle();
  await pumpUntilFound(tester, find.byKey(const ValueKey('email-field')));
  await tester.enterText(
    find.byKey(const ValueKey('email-field')),
    'legacy@onair.test',
  );
  await tester.enterText(
    find.byKey(const ValueKey('password-field')),
    MockAuthRepository.legacyPassword,
  );
  await tapVisible(
    tester,
    find.byKey(const ValueKey('email-submit-button')),
    dismissKeyboard: true,
  );
  await pumpUntilAbsent(tester, find.byKey(const ValueKey('email-field')));
  await pumpUntilFound(tester, home);

  // Save the first apartment on the search results.
  await tester.tap(home);
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.searchAction));
  await tester.pumpAndSettle();
  await pumpUntilFound(tester, find.byType(PropertyCard));
  final title = tester
      .widget<PropertyCard>(find.byType(PropertyCard).first)
      .title;
  await tapVisible(tester, find.byTooltip(l10n.favoriteAdd).first);
  await pumpUntilFound(tester, find.byTooltip(l10n.favoriteRemove));

  GoRouter.of(
    tester.element(find.byType(PropertyCard).first),
  ).go(AppRoutes.favorites);
  await pumpUntilFound(tester, find.byType(FavoritesScreen));
  final liveCard = find.descendant(
    of: find.byType(FavoritesScreen),
    matching: find.byType(PropertyCard),
  );
  await pumpUntilFound(tester, liveCard);
  expect(tester.widget<PropertyCard>(liveCard).title, title);

  // The office unpublishes it, then the guest pulls to refresh.
  final context = tester.element(find.byType(FavoritesScreen));
  (context.read<ListingsRepository>() as MockListingsRepository).unpublish(
    context.read<FavoritesCubit>().state.ids.single,
  );
  await tester.fling(liveCard, const Offset(0, 600), 1000);
  await tester.pump();
  await pumpUntilFound(tester, find.byType(UnavailablePropertyCard));
  await tester.pumpAndSettle();

  expect(find.text(l10n.favoritesUnavailable), findsOneWidget);
  expect(liveCard, findsNothing);
  expect(find.text(title), findsNothing);

  // The card leads nowhere.
  await tester.tap(find.text(l10n.favoritesUnavailable));
  await tester.pumpAndSettle();
  expect(find.byType(FavoritesScreen), findsOneWidget);
  expect(find.text(l10n.bookNow), findsNothing);

  // The heart still removes it.
  await tapVisible(tester, find.byTooltip(l10n.favoriteRemove));
  await pumpUntilFound(tester, find.text(l10n.favoritesEmpty));
  expect(find.byType(UnavailablePropertyCard), findsNothing);
}
