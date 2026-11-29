import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/favorites/presentation/favorites_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_listings_repository.dart';
import '../../helpers/favorite_samples.dart';
import '../../helpers/gated_favorites_repository.dart';

void main() {
  testWidgets('a failed load offers a retry that brings the list', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('ar'));
    final authRepository = FakeAuthRepository()
      ..account = GuestAccount(
        id: 'guest',
        status: AccountStatus.incomplete,
        email: 'guest@example.test',
      );
    final auth = AuthCubit(authRepository);
    final repository = GatedFavoritesRepository(['only']);
    final gate = repository.holdNextList();
    final favorites = FavoritesCubit(
      repository: repository,
      listings: FakeListingsRepository()
        ..propertyResponses.add(sampleFavoriteProperty('only')),
      auth: auth,
    );
    addTearDown(authRepository.dispose);
    addTearDown(auth.close);
    addTearDown(favorites.close);
    await auth.restore();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<FavoritesCubit>.value(value: favorites),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: OnAirTheme.light,
          home: const FavoritesScreen(),
        ),
      ),
    );
    await tester.pump();
    gate.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.favoritesLoadFailed), findsOneWidget);

    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.favoritesLoadFailed), findsNothing);
    expect(find.byTooltip(l10n.favoriteRemove), findsOneWidget);
  });

  testWidgets(
    'removing the last card empties the list at once; a failure brings it '
    'back with a message',
    (tester) async {
      final l10n = lookupAppLocalizations(const Locale('ar'));
      final authRepository = FakeAuthRepository()
        ..account = GuestAccount(
          id: 'guest',
          status: AccountStatus.incomplete,
          email: 'guest@example.test',
        );
      final auth = AuthCubit(authRepository);
      final repository = GatedFavoritesRepository(['only']);
      final favorites = FavoritesCubit(
        repository: repository,
        listings: FakeListingsRepository()
          ..propertyResponses.add(sampleFavoriteProperty('only')),
        auth: auth,
      );
      addTearDown(authRepository.dispose);
      addTearDown(auth.close);
      addTearDown(favorites.close);
      await auth.restore();

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: auth),
            BlocProvider<FavoritesCubit>.value(value: favorites),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: OnAirTheme.light,
            home: const FavoritesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byTooltip(l10n.favoriteRemove));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.favoriteRemove));
      await tester.pumpAndSettle();
      expect(find.text(l10n.favoritesEmpty), findsOneWidget);

      repository.fail('only');
      await tester.pumpAndSettle();
      expect(find.byTooltip(l10n.favoriteRemove), findsOneWidget);
      expect(find.text(l10n.favoriteSaveFailed), findsOneWidget);
    },
  );
}
