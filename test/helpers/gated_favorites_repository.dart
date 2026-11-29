import 'dart:async';

import 'package:on_air/features/favorites/domain/favorites_repository.dart';

/// A [FavoritesRepository] whose saves and removals wait until the test
/// answers them with [succeed] or [fail].
final class GatedFavoritesRepository implements FavoritesRepository {
  GatedFavoritesRepository(List<String> ids) : _ids = List.of(ids);

  final List<String> _ids;
  final Map<String, Completer<void>> _pending = {};
  final List<String> calls = [];
  Completer<void>? _listGate;

  /// Holds the next list read until the returned completer completes. The
  /// read answers with the ids saved when it was requested.
  Completer<void> holdNextList() => _listGate = Completer<void>();

  void succeed(String propertyId) => _pending.remove(propertyId)!.complete();

  void fail(String propertyId) =>
      _pending.remove(propertyId)!.completeError(Exception('offline'));

  @override
  Future<List<String>> listPropertyIds(String userId) async {
    final snapshot = List.of(_ids);
    final gate = _listGate;
    _listGate = null;
    if (gate != null) await gate.future;
    return snapshot;
  }

  @override
  Future<void> add(String userId, String propertyId) async {
    await _wait('add', propertyId);
    _ids
      ..remove(propertyId)
      ..insert(0, propertyId);
  }

  @override
  Future<void> remove(String userId, String propertyId) async {
    await _wait('remove', propertyId);
    _ids.remove(propertyId);
  }

  Future<void> _wait(String operation, String propertyId) {
    calls.add('$operation $propertyId');
    return (_pending[propertyId] = Completer<void>()).future;
  }
}
