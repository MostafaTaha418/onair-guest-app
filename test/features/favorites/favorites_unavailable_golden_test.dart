@Tags(['golden'])
library;

import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/favorites/data/memory_favorites_repository.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/favorites/presentation/favorites_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_listings_repository.dart';
import '../../helpers/favorite_samples.dart';

/// T006 (US1): one unavailable favorite between two live cards.
void main() {
  Widget surface({
    required ThemeMode themeMode,
    required Locale locale,
    required double textScale,
    required double width,
    required double height,
  }) => SizedBox(
    width: width,
    height: height,
    child: _Favorites(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: OnAirTheme.light,
        darkTheme: OnAirTheme.dark,
        themeMode: themeMode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: const FavoritesScreen(),
      ),
    ),
  );

  for (final (themeName, themeMode) in [
    ('light', ThemeMode.light),
    ('dark', ThemeMode.dark),
  ]) {
    for (final (localeName, locale) in [
      ('ar_rtl', const Locale('ar')),
      ('en_ltr', const Locale('en')),
    ]) {
      for (final (scaleName, textScale) in [('1_0', 1.0), ('1_3', 1.3)]) {
        // Tall enough to show the unavailable card under a full live card.
        for (final (width, height) in [(320.0, 960.0), (800.0, 1200.0)]) {
          final variant =
              '${themeName}_${localeName}_${scaleName}_${width.toInt()}';
          unawaited(
            goldenTest(
              'favorites with an unavailable apartment — $variant',
              fileName: 'favorites_unavailable_$variant',
              constraints: BoxConstraints(
                maxWidth: width + 40,
                maxHeight: height + 80,
              ),
              pumpBeforeTest: (tester) async {
                for (var frame = 0; frame < 4; frame++) {
                  await tester.pump(const Duration(milliseconds: 100));
                }
              },
              builder: () => GoldenTestScenario(
                name: variant,
                child: surface(
                  themeMode: themeMode,
                  locale: locale,
                  textScale: textScale,
                  width: width,
                  height: height,
                ),
              ),
            ),
          );
        }
      }
    }
  }
}

/// A signed-in guest with three favorites; the middle one is unpublished.
final class _Favorites extends StatefulWidget {
  const _Favorites({required this.child});

  final Widget child;

  @override
  State<_Favorites> createState() => _FavoritesState();
}

final class _FavoritesState extends State<_Favorites> {
  final _authRepository = FakeAuthRepository()
    ..account = GuestAccount(
      id: 'guest',
      status: AccountStatus.incomplete,
      email: 'guest@example.test',
    );
  late final _auth = AuthCubit(_authRepository);
  late final FavoritesCubit _favorites;

  @override
  void initState() {
    super.initState();
    final repository = MemoryFavoritesRepository();
    for (final id in ['last', 'gone', 'first']) {
      unawaited(repository.add('guest', id));
    }
    _favorites = FavoritesCubit(
      repository: repository,
      listings: FakeListingsRepository()
        ..propertyResponses.addAll([
          sampleFavoriteProperty('first'),
          AppFailure(ErrorMapper.fromCode('NOT_FOUND')),
          sampleFavoriteProperty('last', title: 'شقة هادية قريبة من الكورنيش'),
        ]),
      auth: _auth,
    );
    unawaited(_auth.restore());
  }

  @override
  void dispose() {
    unawaited(_favorites.close());
    unawaited(_auth.close());
    unawaited(_authRepository.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<FavoritesCubit>.value(
    value: _favorites,
    child: widget.child,
  );
}
