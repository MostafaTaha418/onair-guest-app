import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/favorites/domain/favorites_repository.dart';
import 'package:on_air/features/listings/domain/listing_card.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';

/// One saved apartment, in the saved order. [card] is null when the apartment
/// is no longer published: nothing but its id is shown then.
final class FavoriteEntry {
  const FavoriteEntry(this.id, {this.card});

  final String id;
  final ListingCard? card;

  bool get available => card != null;
}

final class FavoritesState {
  const FavoritesState({
    this.userId,
    this.ids = const {},
    this.saved = const [],
    this.busyIds = const {},
    this.loading = false,
    this.error = false,
  });

  final String? userId;

  /// What the hearts show, including changes the server has not answered yet.
  final Set<String> ids;

  /// Loaded apartments in the saved order. One waiting to be removed stays
  /// here, hidden from [entries], so a failed request restores it in place.
  final List<FavoriteEntry> saved;
  final Set<String> busyIds;
  final bool loading;
  final bool error;

  /// What the favorites list shows.
  List<FavoriteEntry> get entries => [
    for (final entry in saved)
      if (ids.contains(entry.id)) entry,
  ];

  bool contains(String id) => ids.contains(id);
  bool isBusy(String id) => busyIds.contains(id);

  FavoritesState copyWith({
    Set<String>? ids,
    List<FavoriteEntry>? saved,
    Set<String>? busyIds,
    bool? loading,
    bool? error,
  }) => FavoritesState(
    userId: userId,
    ids: ids ?? this.ids,
    saved: saved ?? this.saved,
    busyIds: busyIds ?? this.busyIds,
    loading: loading ?? this.loading,
    error: error ?? this.error,
  );
}

final class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required this.repository,
    required this.listings,
    required AuthCubit auth,
  }) : super(const FavoritesState()) {
    _subscription = auth.stream.listen(_onAuthChanged);
    _onAuthChanged(auth.state);
  }

  final FavoritesRepository repository;
  final ListingsRepository listings;
  late final StreamSubscription<AuthState> _subscription;
  int _generation = 0;

  void _onAuthChanged(AuthState auth) {
    if (isClosed) return;
    if (auth is SignedIn) {
      if (state.userId == auth.account.id) return;
      emit(FavoritesState(userId: auth.account.id, loading: true));
      unawaited(refresh());
    } else if (auth is SignedOut ||
        auth is SessionEnded ||
        auth is SigningOut) {
      _generation++;
      emit(const FavoritesState());
    }
  }

  Future<void> refresh() async {
    final userId = state.userId;
    if (userId == null) return;
    final generation = ++_generation;
    emit(state.copyWith(loading: true, error: false));
    try {
      final ids = await repository.listPropertyIds(userId);
      if (isClosed || generation != _generation) return;
      emit(state.copyWith(ids: ids.toSet()));
      final entries = <FavoriteEntry>[];
      for (final id in ids) {
        entries.add(await _entry(id));
        if (isClosed || generation != _generation) return;
      }
      emit(state.copyWith(saved: entries, loading: false));
    } on Object {
      if (isClosed || generation != _generation) return;
      emit(state.copyWith(loading: false, error: true));
    }
  }

  /// Only the server's "not there" answer marks an apartment unavailable; any
  /// other failure fails the whole load, which keeps the last list.
  Future<FavoriteEntry> _entry(String id) async {
    try {
      final property = await listings.property(id);
      return FavoriteEntry(
        id,
        card: ListingCard(
          id: property.id,
          title: property.title,
          propertyType: property.propertyType,
          areaName: property.areaName,
          cityName: property.cityName,
          cover: property.images.firstOrNull,
          nightlyPrice: property.nightlyPrice,
          ratingAvg: property.ratingAvg,
          reviewCount: property.reviewCount,
          stay: null,
        ),
      );
    } on AppFailure catch (failure) {
      final code = failure.error.code;
      if (code != ErrorCode.notFound &&
          code != ErrorCode.propertyNotAvailable) {
        rethrow;
      }
      return FavoriteEntry(id);
    }
  }

  Future<void> toggle(ListingCard card) =>
      state.contains(card.id) ? remove(card.id) : _change(card.id, card);

  /// Removes a saved apartment, including an unavailable one without a card.
  Future<void> remove(String id) async {
    if (state.contains(id)) await _change(id, null);
  }

  /// Saves [id] with its [card], or removes it when [card] is null. The heart
  /// changes at once; a failed request puts it back and rethrows (FR-002).
  Future<void> _change(String id, ListingCard? card) async {
    final userId = state.userId;
    if (userId == null || state.loading || state.isBusy(id)) return;
    final saving = card != null;
    final previous = state.saved.where((item) => item.id == id).firstOrNull;
    final entry = saving ? FavoriteEntry(id, card: card) : null;
    emit(
      state.copyWith(
        ids: saving ? {...state.ids, id} : state.ids.difference({id}),
        saved: entry == null
            ? null
            : [entry, ...state.saved.where((item) => item.id != id)],
        busyIds: {...state.busyIds, id},
      ),
    );
    try {
      if (saving) {
        await repository.add(userId, id);
      } else {
        await repository.remove(userId, id);
      }
      if (isClosed || state.userId != userId) return;
      _settle(id, isSaved: saving, entry: entry);
      // A load that is still running may have read the list before this.
      if (state.loading) unawaited(refresh());
    } on Object {
      if (!isClosed && state.userId == userId) {
        _settle(id, isSaved: !saving, entry: previous);
      }
      rethrow;
    } finally {
      if (!isClosed && state.userId == userId) {
        final busy = {...state.busyIds}..remove(id);
        emit(state.copyWith(busyIds: busy));
      }
    }
  }

  /// Makes [id] saved or not saved, whatever a load did in the meantime. A
  /// saved apartment keeps its place; [entry] is used only if it is missing.
  void _settle(String id, {required bool isSaved, FavoriteEntry? entry}) {
    final saved = [...state.saved];
    if (!isSaved) {
      saved.removeWhere((item) => item.id == id);
    } else if (entry != null && !saved.any((item) => item.id == id)) {
      saved.insert(0, entry);
    }
    emit(
      state.copyWith(
        ids: isSaved ? {...state.ids, id} : state.ids.difference({id}),
        saved: saved,
      ),
    );
  }

  @override
  Future<void> close() async {
    ++_generation;
    await _subscription.cancel();
    await super.close();
  }
}
