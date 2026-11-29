import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/favorites/data/memory_favorites_repository.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_listings_repository.dart';
import '../../helpers/favorite_samples.dart';

void main() {
  late FakeAuthRepository authRepository;
  late AuthCubit auth;
  late MemoryFavoritesRepository repository;
  late FakeListingsRepository listings;

  setUp(() async {
    authRepository = FakeAuthRepository()
      ..account = GuestAccount(
        id: 'guest',
        status: AccountStatus.incomplete,
        email: 'guest@example.test',
      );
    auth = AuthCubit(authRepository);
    await auth.restore();
    repository = MemoryFavoritesRepository();
    // The newest save comes first: first, gone, last.
    for (final id in ['last', 'gone', 'first']) {
      await repository.add('guest', id);
    }
    listings = FakeListingsRepository();
  });

  tearDown(() async {
    await auth.close();
    await authRepository.dispose();
  });

  FavoritesCubit build() => FavoritesCubit(
    repository: repository,
    listings: listings,
    auth: auth,
  );

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  List<(String, bool)> shape(FavoritesCubit cubit) => [
    for (final entry in cubit.state.entries) (entry.id, entry.available),
  ];

  for (final code in ['NOT_FOUND', 'PROPERTY_NOT_AVAILABLE']) {
    blocTest<FavoritesCubit, FavoritesState>(
      'keeps an unpublished apartment ($code) as unavailable, in order',
      build: () {
        listings.propertyResponses.addAll([
          sampleFavoriteProperty('first'),
          AppFailure(ErrorMapper.fromCode(code)),
          sampleFavoriteProperty('last'),
        ]);
        return build();
      },
      act: (_) => settle(),
      verify: (cubit) {
        expect(shape(cubit), [
          ('first', true),
          ('gone', false),
          ('last', true),
        ]);
        expect(cubit.state.contains('gone'), isTrue);
        expect(cubit.state.error, isFalse);
        expect(cubit.state.loading, isFalse);
      },
    );
  }

  blocTest<FavoritesCubit, FavoritesState>(
    'remove clears an unavailable entry once, even on a double tap',
    build: () {
      listings.propertyResponses.addAll([
        sampleFavoriteProperty('first'),
        AppFailure(ErrorMapper.fromCode('NOT_FOUND')),
        sampleFavoriteProperty('last'),
      ]);
      return build();
    },
    act: (cubit) async {
      await settle();
      await Future.wait([cubit.remove('gone'), cubit.remove('gone')]);
    },
    verify: (cubit) async {
      expect(shape(cubit), [('first', true), ('last', true)]);
      expect(cubit.state.contains('gone'), isFalse);
      expect(cubit.state.busyIds, isEmpty);
      expect(await repository.listPropertyIds('guest'), ['first', 'last']);
    },
  );

  blocTest<FavoritesCubit, FavoritesState>(
    'remove never saves an apartment that is not a favorite',
    build: build,
    act: (cubit) async {
      await settle();
      await cubit.remove('stranger');
    },
    verify: (cubit) async {
      expect(await repository.listPropertyIds('guest'), hasLength(3));
    },
  );

  blocTest<FavoritesCubit, FavoritesState>(
    'a failed load is an error, never an unavailable apartment',
    build: () {
      listings.propertyResponses.addAll([
        sampleFavoriteProperty('first'),
        AppFailure(ErrorMapper.noResponse()),
      ]);
      return build();
    },
    act: (_) => settle(),
    verify: (cubit) {
      expect(cubit.state.error, isTrue);
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.entries, isEmpty);
    },
  );

  blocTest<FavoritesCubit, FavoritesState>(
    'a failed refresh keeps the last loaded list',
    build: build,
    act: (cubit) async {
      await settle();
      listings.propertyResponses.add(
        AppFailure(ErrorMapper.fromCode('INTERNAL')),
      );
      await cubit.refresh();
    },
    verify: (cubit) {
      expect(cubit.state.error, isTrue);
      expect(shape(cubit), [
        ('first', true),
        ('gone', true),
        ('last', true),
      ]);
    },
  );

  test('a published again apartment turns available on refresh', () async {
    listings.propertyResponses.addAll([
      sampleFavoriteProperty('first'),
      AppFailure(ErrorMapper.fromCode('NOT_FOUND')),
      sampleFavoriteProperty('last'),
    ]);
    final cubit = build();
    addTearDown(cubit.close);
    await settle();
    expect(shape(cubit)[1], ('gone', false));

    await cubit.refresh();
    expect(shape(cubit)[1], ('gone', true));
  });
}
