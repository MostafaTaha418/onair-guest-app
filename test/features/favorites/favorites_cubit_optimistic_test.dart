import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/listings/domain/listing_card.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_listings_repository.dart';
import '../../helpers/gated_favorites_repository.dart';

/// FR-002: the heart changes at once and goes back if the request fails.
void main() {
  late FakeAuthRepository authRepository;
  late AuthCubit auth;
  late GatedFavoritesRepository repository;
  late FavoritesCubit favorites;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() async {
    authRepository = FakeAuthRepository()
      ..account = GuestAccount(
        id: 'guest',
        status: AccountStatus.incomplete,
        email: 'guest@example.test',
      );
    auth = AuthCubit(authRepository);
    await auth.restore();
    repository = GatedFavoritesRepository(['a', 'b', 'c']);
    favorites = FavoritesCubit(
      repository: repository,
      listings: FakeListingsRepository(),
      auth: auth,
    );
    await settle();
  });

  tearDown(() async {
    await favorites.close();
    await auth.close();
    await authRepository.dispose();
  });

  List<String> shown() => [
    for (final entry in favorites.state.entries) entry.id,
  ];

  final card = ListingCard.fromJson(const {
    'id': 'new',
    'title': 'شقة',
    'property_type': 'apartment',
    'area_name': 'رأس البر',
    'city_name': 'دمياط',
    'nightly_price_minor': 150000,
  });

  test('saving fills the heart before the server answers', () async {
    final save = favorites.toggle(card);
    expect(favorites.state.contains('new'), isTrue);
    expect(favorites.state.isBusy('new'), isTrue);
    expect(shown(), ['new', 'a', 'b', 'c']);

    repository.succeed('new');
    await save;
    expect(shown(), ['new', 'a', 'b', 'c']);
    expect(favorites.state.busyIds, isEmpty);
  });

  test('a failed save empties the heart again and reports it', () async {
    final save = expectLater(favorites.toggle(card), throwsException);
    repository.fail('new');
    await save;
    expect(favorites.state.contains('new'), isFalse);
    expect(shown(), ['a', 'b', 'c']);
    expect(favorites.state.busyIds, isEmpty);
  });

  test('removing clears the heart before the server answers', () async {
    final removal = favorites.remove('b');
    expect(favorites.state.contains('b'), isFalse);
    expect(favorites.state.isBusy('b'), isTrue);
    expect(shown(), ['a', 'c']);

    repository.succeed('b');
    await removal;
    expect(shown(), ['a', 'c']);
    expect(await repository.listPropertyIds('guest'), ['a', 'c']);
  });

  test('a failed removal restores the apartment in its place', () async {
    final removal = expectLater(favorites.remove('b'), throwsException);
    repository.fail('b');
    await removal;
    expect(favorites.state.contains('b'), isTrue);
    expect(shown(), ['a', 'b', 'c']);
  });

  for (final order in [
    ['a', 'b'],
    ['b', 'a'],
  ]) {
    test('two failed removals keep the saved order ($order)', () async {
      final removals = [
        expectLater(favorites.remove('b'), throwsException),
        expectLater(favorites.remove('a'), throwsException),
      ];
      expect(shown(), ['c']);

      order.forEach(repository.fail);
      await Future.wait(removals);
      expect(shown(), ['a', 'b', 'c']);
    });
  }

  test('a second tap while in flight changes nothing', () async {
    final first = favorites.toggle(card);
    await favorites.toggle(card);
    expect(favorites.state.contains('new'), isTrue);
    expect(repository.calls, ['add new']);

    repository.succeed('new');
    await first;
  });

  test('a load that predates the change cannot undo it', () async {
    final removal = favorites.remove('b');
    // The list is read while the server still holds the apartment.
    await favorites.refresh();
    repository.succeed('b');
    await removal;
    await settle();
    expect(favorites.state.contains('b'), isFalse);
    expect(shown(), ['a', 'c']);
  });

  test('a load still running when the change lands is restarted', () async {
    final removal = favorites.remove('b');
    final gate = repository.holdNextList();
    final stale = favorites.refresh();
    repository.succeed('b');
    await removal;
    gate.complete();
    await stale;
    await settle();
    expect(favorites.state.loading, isFalse);
    expect(shown(), ['a', 'c']);
  });

  test('a failure after sign-out leaves nothing behind', () async {
    final removal = expectLater(favorites.remove('b'), throwsException);
    authRepository.account = null;
    await auth.restore();
    await settle();
    repository.fail('b');
    await removal;
    expect(favorites.state.ids, isEmpty);
    expect(favorites.state.entries, isEmpty);
    expect(favorites.state.busyIds, isEmpty);
  });
}
