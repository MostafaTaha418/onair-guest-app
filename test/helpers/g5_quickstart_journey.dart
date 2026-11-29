import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/config/mock_backend.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/design_system/components/property_card.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/favorites/presentation/favorites_screen.dart';
import 'package:on_air/features/property/presentation/widgets/property_favorite_action.dart';
import 'package:on_air/features/reviews/data/memory_reviews_write_repository.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';
import 'package:on_air/features/reviews/presentation/review_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'booking_journey.dart';
import 'fake_booking_backend.dart';
import 'mock_app.dart';
import 'pump_until_found.dart';

// T032: the `quickstart.md` steps the three story journeys leave out. Shared
// by the host widget tests and the
// `integration_test/g5_quickstart_mock_test.dart` device run.

/// Scenario A, steps 1 and 6–7: the booking is opened from «حجوزاتي», then
/// each review notification lands on it showing what the notification says.
Future<void> runReviewModerationJourney(WidgetTester tester) async {
  const completed = 'b0000000-0000-4000-8000-000000000005';
  final l10n = lookupAppLocalizations(const Locale('ar'));
  pinHostTestView(tester, physicalSize: const Size(800, 1600));
  CairoTime.initialize();
  SharedPreferences.setMockInitialValues({});

  final backend = FakeBookingBackend(
    actionRegistry: BookingActionRegistry.g5(),
  );
  addTearDown(backend.dispose);
  final auth = MockAuthRepository();
  addTearDown(auth.dispose);
  await auth.signUpEmail(
    'مستأجر تجريبي',
    'guest@mock.onair.test',
    'Password123!',
    MockBackend.termsVersion,
  );
  await auth.verifyEmailCode(
    'guest@mock.onair.test',
    MockBackend.verificationCode,
  );
  auth.activatePhone(userId: auth.account!.id, phoneE164: '+201000000001');
  await bootApp(tester, backend, auth);

  void go(String location) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);

  final rate = find.byKey(const ValueKey('primary-submit_review'));
  final send = find.byKey(const ValueKey('review-send'));

  /// Opens the newest notification titled [title] from the list.
  Future<void> openNotification(String title) async {
    go(AppRoutes.home);
    await tester.pumpAndSettle();
    go(AppRoutes.notifications);
    await pumpUntilFound(tester, find.text(title));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(title).first);
    await pumpUntilFound(tester, find.text(l10n.bookingStayTitle));
    await tester.pumpAndSettle();
  }

  Future<void> review(int stars) async {
    await tapVisible(tester, rate);
    await pumpUntilFound(tester, find.byType(ReviewScreen));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(ValueKey('review-star-$stars')));
    await tester.pump();
    await tapVisible(tester, send, dismissKeyboard: true);
    await pumpUntilAbsent(tester, find.byType(ReviewScreen));
    await pumpUntilFound(tester, find.text(l10n.reviewStatusPending));
    await pumpUntilAbsent(tester, find.text(l10n.reviewThanks));
  }

  // 1. «حجوزاتي» → the past stay offers «قيّم إقامتك».
  go(AppRoutes.bookings);
  await pumpUntilFound(tester, find.text(l10n.bookingsTabPast));
  await tester.tap(find.text(l10n.bookingsTabPast));
  await tester.pumpAndSettle();
  final card = find.byKey(const ValueKey(completed));
  await pumpUntilFound(tester, card);
  await tapVisible(tester, card);
  await pumpUntilFound(tester, rate);

  // 7a. The `stay.completed` invite lands on the same action.
  await backend.server.notifyGuest('stay.completed', completed);
  await openNotification(l10n.notifStayCompletedTitle);
  expect(rate, findsOneWidget);
  await review(4);
  final reviews =
      tester.element(find.byType(Scaffold).first).read<ReviewsWriteRepository>()
          as MemoryReviewsWriteRepository;

  // 6–7b. Approved: «منشور», with nothing more to send.
  await reviews.moderate(completed, ReviewStatus.published);
  await openNotification(l10n.notifReviewApprovedTitle);
  expect(find.text(l10n.reviewStatusPublished), findsOneWidget);
  expect(rate, findsNothing);

  // Rejected and final: «غير مقبول», still no second review.
  await reviews.moderate(completed, ReviewStatus.rejected);
  await openNotification(l10n.notifReviewRejectedTitle);
  expect(find.text(l10n.reviewStatusRejected), findsOneWidget);
  expect(rate, findsNothing);

  // Rejected, and the server lists the action again.
  await reviews.moderate(
    completed,
    ReviewStatus.rejected,
    allowResubmit: true,
  );
  await openNotification(l10n.notifReviewRejectedTitle);
  expect(find.text(l10n.reviewStatusRejected), findsOneWidget);
  expect(rate, findsOneWidget);
  await review(5);
  expect(rate, findsNothing);
  expect(reviews.stored, 2);
}

/// Scenario B, steps 1–2: apartments saved from the home feed, the search
/// results and the details agree everywhere, and fast taps leave one result.
Future<void> runFavoriteSurfacesJourney(WidgetTester tester) async {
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

  void go(String location) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);
  FavoritesCubit favorites() =>
      tester.element(find.byType(Scaffold).first).read<FavoritesCubit>();
  Finder heartOf(Finder card, String tooltip) =>
      find.descendant(of: card, matching: find.byTooltip(tooltip));

  /// Saves the first card on screen that is not saved yet.
  Future<Finder> saveFirstUnsaved() async {
    await pumpUntilFound(tester, find.byType(PropertyCard));
    final tag = tester
        .widgetList<PropertyCard>(find.byType(PropertyCard))
        .firstWhere((card) => !card.isFavorite)
        .heroTag;
    // The tag is unique on a screen; an apartment's title is not.
    final card = find.byWidgetPredicate(
      (widget) => widget is PropertyCard && widget.heroTag == tag,
    );
    final before = favorites().state.ids.length;
    await tapVisible(tester, heartOf(card, l10n.favoriteAdd));
    await tester.pumpAndSettle();
    expect(favorites().state.ids, hasLength(before + 1));
    expect(heartOf(card, l10n.favoriteRemove), findsOneWidget);
    return card;
  }

  // 1a. From the home feed. «متاحة اليوم» loads on its own and pushes the
  // newest section down, so wait for its cards first.
  await pumpUntilFound(
    tester,
    find.byWidgetPredicate(
      (widget) =>
          widget is PropertyCard &&
          (widget.heroTag?.startsWith('listing-home-today') ?? false),
      skipOffstage: false,
    ),
  );
  await tester.pumpAndSettle();
  await saveFirstUnsaved();

  // 1b. From the search results.
  go(AppRoutes.search);
  await pumpUntilFound(tester, find.text(l10n.searchAction));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.searchAction));
  await tester.pumpAndSettle();
  final searched = await saveFirstUnsaved();

  // 2. Fast taps on one heart: the last tap that was accepted wins, and the
  // apartment is saved once at most.
  final searchedTitle = tester.widget<PropertyCard>(searched).title;
  final before = favorites().state.ids.toSet();
  final heart = heartOf(searched, l10n.favoriteRemove);
  await tester.ensureVisible(heart);
  await tester.pumpAndSettle();
  final at = tester.getCenter(heart);
  for (var tap = 0; tap < 4; tap++) {
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pumpAndSettle();
  final shown = tester.widget<PropertyCard>(searched);
  expect(shown.title, searchedTitle);
  expect(favorites().state.busyIds, isEmpty);
  expect(favorites().state.ids.length, anyOf(1, 2));
  expect(favorites().state.ids.length == before.length, shown.isFavorite);
  // Leave it saved.
  if (!shown.isFavorite) {
    await tapVisible(tester, heartOf(searched, l10n.favoriteAdd));
    await tester.pumpAndSettle();
  }
  expect(favorites().state.ids, before);

  // 1c. From the details of a third apartment.
  const third = '00000000-0000-4000-8000-000000000020';
  expect(favorites().state.ids, isNot(contains(third)));
  go(AppRoutes.property(third));
  final detailsHeart = find.descendant(
    of: find.byType(PropertyFavoriteAction),
    matching: find.byTooltip(l10n.favoriteAdd),
  );
  await pumpUntilFound(tester, detailsHeart);
  await tapVisible(tester, detailsHeart);
  await pumpUntilFound(
    tester,
    find.descendant(
      of: find.byType(PropertyFavoriteAction),
      matching: find.byTooltip(l10n.favoriteRemove),
    ),
  );
  await tester.pumpAndSettle();

  // «المفضلة» lists all three, each once.
  go(AppRoutes.favorites);
  await pumpUntilFound(tester, find.byType(FavoritesScreen));
  await tester.pumpAndSettle();
  expect(favorites().state.entries, hasLength(3));
  expect(
    {for (final entry in favorites().state.entries) entry.id},
    hasLength(3),
  );
  expect(find.text(searchedTitle), findsOneWidget);
}
