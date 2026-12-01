import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/bookings/data/mock_booking_server.dart';
import 'package:on_air/features/favorites/domain/favorites_repository.dart';
import 'package:on_air/features/listings/data/mock_listings_repository.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';

import 'mock_app.dart';

/// The mock fixtures grown to a realistic maximum for the scroll measurements
/// (008 T048). They are built in memory from the committed fixtures, so the
/// bundled files and the tests that count them stay as they are.
const perfBookingCount = 60;
const perfNotificationCount = 200;
const perfReviewCount = 150;
const perfFavoriteCount = 40;

/// `prop-deposit-percent`, the fixture apartment that has reviews.
const perfReviewedPropertyId = '00000000-0000-4000-8000-00000000001f';

/// The mock app, signed in on Home, with the server whose data it shows.
Future<({MockBookingServer server, void Function(String) go})>
bootSignedInMockApp(
  WidgetTester tester, {
  ListingsRepository? listings,
  FavoritesRepository? favorites,
}) async {
  final auth = MockAuthRepository();
  addTearDown(auth.dispose);
  await auth.signInEmail(
    'legacy@onair.test',
    MockAuthRepository.legacyPassword,
  );
  await bootMockApp(
    tester,
    auth: auth,
    listings: listings,
    favorites: favorites,
  );
  final context = tester.element(
    find.byKey(const ValueKey('home-search-box')),
  );
  final router = GoRouter.of(context);
  return (
    server: context.read<MockBookingServer?>()!,
    go: router.go,
  );
}

String _id(int group, int index) =>
    '00000000-0000-4000-${(0x8000 + group).toRadixString(16)}-'
    '${index.toRadixString(16).padLeft(12, '0')}';

/// Fills the Current tab with [perfBookingCount] bookings in its statuses.
Future<void> seedPerfBookings(MockBookingServer server) async {
  const current = {
    'payment_verifying',
    'awaiting_owner',
    'confirmed',
    'checked_in',
  };
  final all = await server.bookings;
  final templates = [
    for (final booking in all.values)
      if (current.contains(booking['status'])) booking,
  ];
  // A live countdown. A deadline already passed would make every card ask the
  // server again while scrolling.
  final deadline = DateTime.now()
      .toUtc()
      .add(const Duration(hours: 12))
      .toIso8601String();
  all.clear();
  for (var index = 0; index < perfBookingCount; index++) {
    final template = templates[index % templates.length];
    final id = _id(0x1000, index);
    all[id] = {
      ...template,
      'id': id,
      if (template['owner_response_deadline'] != null)
        'owner_response_deadline': deadline,
    };
  }
}

/// [perfNotificationCount] notifications, newest first, ten minutes apart.
Future<void> seedPerfNotifications(MockBookingServer server) async {
  final rows = await server.notifications;
  final templates = List.of(rows);
  final newest = DateTime.utc(2026, 10, 30, 8);
  rows
    ..clear()
    ..addAll([
      for (var index = 0; index < perfNotificationCount; index++)
        {
          ...templates[index % templates.length],
          'id': _id(0x2000, index),
          'created_at': newest
              .subtract(Duration(minutes: index * 10))
              .toIso8601String(),
        },
    ]);
}

/// Listings whose [perfReviewedPropertyId] has [perfReviewCount] approved
/// reviews. No artificial latency: the list is measured, not the wait.
ListingsRepository perfListings() => MockListingsRepository(
  latency: Duration.zero,
  loader: (path) async {
    final raw = await rootBundle.loadString(path);
    if (!path.endsWith('/reviews.json')) return raw;
    final all = jsonDecode(raw) as Map<String, dynamic>;
    final approved = [
      for (final review in all[perfReviewedPropertyId] as List<dynamic>)
        if ((review as Map<String, dynamic>)['status'] == 'approved') review,
    ];
    all[perfReviewedPropertyId] = [
      for (var index = 0; index < perfReviewCount; index++)
        {...approved[index % approved.length], 'id': _id(0x3000, index)},
    ];
    return jsonEncode(all);
  },
);

/// A guest who saved [perfFavoriteCount] of the generated apartments.
final class PerfFavoritesRepository implements FavoritesRepository {
  /// The generated fixtures start at number 100.
  static String _propertyId(int number) =>
      '00000000-0000-4000-8000-${number.toRadixString(16).padLeft(12, '0')}';

  @override
  Future<List<String>> listPropertyIds(String userId) async => [
    for (var index = 0; index < perfFavoriteCount; index++)
      _propertyId(100 + index),
  ];

  @override
  Future<void> add(String userId, String propertyId) async {}

  @override
  Future<void> remove(String userId, String propertyId) async {}
}
