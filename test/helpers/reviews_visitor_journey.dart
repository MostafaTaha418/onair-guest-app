import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/design_system/components/rating_badge.dart';
import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/property/presentation/reviews_cubit.dart';
import 'package:on_air/features/property/presentation/reviews_screen.dart';
import 'package:on_air/features/property/presentation/widgets/property_reviews_section.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import 'mock_app.dart';
import 'pump_until_found.dart';

/// T029 (US3): a signed-out visitor reads an apartment's approved reviews and
/// pages to the last one; an apartment without reviews shows no score. Shared
/// by the host widget test and the
/// `integration_test/reviews_visitor_mock_test.dart` device run.
Future<void> runVisitorReviewsJourney(WidgetTester tester) async {
  // The mock fixtures: 26 approved reviews (and two that are not), and none.
  const reviewed = '00000000-0000-4000-8000-00000000001f';
  const unreviewed = '00000000-0000-4000-8000-000000000020';
  final l10n = lookupAppLocalizations(const Locale('ar'));
  pinHostTestView(tester, physicalSize: const Size(800, 1400));
  await bootMockApp(tester);
  final home = find.byKey(const ValueKey('home-search-box'));
  expect(
    tester.element(home).read<AuthCubit>().state,
    isNot(isA<SignedIn>()),
  );

  void go(String location) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);

  Finder detailsScrollable() => find.byType(Scrollable).first;

  // 1. The details show the average, the count and the latest reviews.
  go(AppRoutes.property(reviewed));
  await pumpUntilFound(tester, find.text(l10n.reviewsCount(26)));
  expect(find.byType(RatingBadge), findsOneWidget);
  final seeAll = find.text(l10n.reviewsSeeAll);
  await tester.scrollUntilVisible(
    seeAll,
    300,
    scrollable: detailsScrollable(),
  );
  await tester.ensureVisible(seeAll);
  await tester.pumpAndSettle();
  expect(find.byType(ReviewTile), findsNWidgets(3));

  // 2. «عرض الكل» opens the full list without asking to sign in.
  await tester.tap(seeAll);
  await pumpUntilFound(
    tester,
    find.descendant(
      of: find.byType(ReviewsScreen),
      matching: find.byType(ReviewTile),
    ),
  );
  final tiles = find.descendant(
    of: find.byType(ReviewsScreen),
    matching: find.byType(ReviewTile),
  );
  ReviewsReady loaded() =>
      tester.element(tiles.first).read<ReviewsCubit>().state as ReviewsReady;
  expect(loaded().items, hasLength(20));
  expect(loaded().nextCursor, isNotNull);

  // 3. Scrolling loads the rest; only approved, short-named reviews arrive.
  final list = find.descendant(
    of: find.byType(ReviewsScreen),
    matching: find.byType(ListView),
  );
  for (
    var attempt = 0;
    attempt < 20 && loaded().nextCursor != null;
    attempt++
  ) {
    await tester.fling(list, const Offset(0, -600), 1500);
    await tester.pumpAndSettle();
  }
  expect(loaded().items, hasLength(26));
  expect(loaded().nextCursor, isNull);
  expect(
    loaded().items.map((review) => review.reviewerShortName),
    everyElement(endsWith('.')),
  );
  expect(find.byKey(const ValueKey('email-field')), findsNothing);

  // 4. Without approved reviews there is no score, only a plain sentence.
  go(AppRoutes.home);
  await pumpUntilFound(tester, home);
  go(AppRoutes.property(unreviewed));
  await pumpUntilFound(tester, find.text(l10n.propertyDescription));
  await tester.pumpAndSettle();
  expect(find.byType(RatingBadge), findsNothing);
  await tester.scrollUntilVisible(
    find.text(l10n.reviewsNone),
    300,
    scrollable: detailsScrollable(),
  );
  expect(find.byType(RatingBadge), findsNothing);
  expect(find.text('0.0'), findsNothing);

  go(AppRoutes.propertyReviews(unreviewed));
  await pumpUntilFound(
    tester,
    find.descendant(
      of: find.byType(ReviewsScreen),
      matching: find.text(l10n.reviewsNone),
    ),
  );
}
