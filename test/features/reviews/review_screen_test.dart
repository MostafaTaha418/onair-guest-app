import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/design_system/components/booking_flow_kit.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/reviews/presentation/review_cubit.dart';
import 'package:on_air/features/reviews/presentation/review_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../helpers/fake_connectivity.dart';
import '../../helpers/gated_reviews_repository.dart';

const _bookingId = 'b0000000-0000-4000-8000-000000000005';

void main() {
  final l10n = lookupAppLocalizations(const Locale('ar'));
  late GatedReviewsRepository reviews;
  late FakeConnectivity connectivity;

  setUp(() {
    reviews = GatedReviewsRepository();
    connectivity = FakeConnectivity();
  });

  tearDown(() => connectivity.dispose());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Opened straight from a link: nothing is underneath to go back to.
    final router = GoRouter(
      initialLocation: AppRoutes.bookingReview(_bookingId),
      routes: [
        GoRoute(
          path: AppRoutes.bookingReviewPattern,
          builder: (_, _) => BlocProvider(
            create: (_) => ReviewCubit(reviews: reviews, bookingId: _bookingId),
            child: const ReviewScreen(bookingId: _bookingId),
          ),
        ),
        GoRoute(
          path: AppRoutes.bookingDetailsPattern,
          builder: (_, _) => const Scaffold(body: Text('details-stub')),
        ),
      ],
    );
    await tester.pumpWidget(
      BlocProvider<ConnectivityCubit>.value(
        value: connectivity.createCubit(),
        child: MaterialApp.router(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: OnAirTheme.light,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder star(int value) => find.byKey(ValueKey('review-star-$value'));
  FlowButton send(WidgetTester tester) =>
      tester.widget(find.byKey(const ValueKey('review-send')));

  testWidgets('stars are labelled 48×48 targets that start on the right', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);

    for (var value = 1; value <= 5; value++) {
      final size = tester.getSize(star(value));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(
        find.bySemanticsLabel(l10n.reviewStarLabel(value)),
        findsOneWidget,
      );
    }
    expect(
      tester.getCenter(star(1)).dx,
      greaterThan(tester.getCenter(star(5)).dx),
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('sending is disabled offline', (tester) async {
    await pump(tester);
    await tester.tap(star(4));
    await tester.pump();
    expect(send(tester).onPressed, isNotNull);

    connectivity.goOffline();
    await tester.pumpAndSettle();
    expect(send(tester).onPressed, isNull);
    expect(find.text(l10n.offline), findsOneWidget);
  });

  testWidgets('a comment past the hint length can still be typed', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'ا' * 520);
    await tester.pump();

    expect(find.text(l10n.reviewCommentCounter(520, 500)), findsOneWidget);
  });

  testWidgets('a failed send keeps the draft and shows the reason', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(star(2));
    await tester.enterText(find.byType(TextField), 'تعليق');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('review-send')));
    await tester.tap(find.byKey(const ValueKey('review-send')));
    await tester.pump();
    expect(send(tester).loading, isTrue);

    reviews.fail();
    await tester.pumpAndSettle();
    expect(find.text(l10n.errorNoConnection), findsOneWidget);
    expect(find.text('تعليق'), findsOneWidget);
    expect(send(tester).onPressed, isNotNull);
  });

  testWidgets('success from a direct link opens the booking with thanks', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(star(5));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('review-send')));
    await tester.tap(find.byKey(const ValueKey('review-send')));
    await tester.pump();
    reviews.succeed();
    await tester.pumpAndSettle();

    expect(find.text('details-stub'), findsOneWidget);
    expect(find.text(l10n.reviewThanks), findsOneWidget);
  });

  testWidgets('a final refusal offers only the way back', (tester) async {
    await pump(tester);
    await tester.tap(star(1));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('review-send')));
    await tester.tap(find.byKey(const ValueKey('review-send')));
    await tester.pump();
    reviews.fail('NOT_FOUND');
    await tester.pumpAndSettle();

    expect(find.text(l10n.notAvailable), findsOneWidget);
    expect(find.byKey(const ValueKey('review-send')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('review-back')));
    await tester.tap(find.byKey(const ValueKey('review-back')));
    await tester.pumpAndSettle();
    expect(find.text('details-stub'), findsOneWidget);
  });
}
