import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/config/mock_backend.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/design_system/components/booking_flow_kit.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/reviews/presentation/review_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'booking_journey.dart';
import 'fake_booking_backend.dart';
import 'pump_until_found.dart';

/// T014 (US2): rate a checked-out stay once, and be refused everywhere else.
/// Shared by the host widget test and the
/// `integration_test/review_mock_test.dart` device run.
Future<void> runReviewJourney(WidgetTester tester) async {
  const completed = 'b0000000-0000-4000-8000-000000000005';
  const confirmed = 'b0000000-0000-4000-8000-000000000001';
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
  final fourStars = find.byKey(const ValueKey('review-star-4'));
  FlowButton sendButton() => tester.widget<FlowButton>(send);

  // 1. A checked-out stay offers the review.
  go(AppRoutes.bookingDetails(completed));
  await pumpUntilFound(tester, rate);
  expect(find.text(l10n.actionRateStay), findsOneWidget);
  await tester.tap(rate);
  await pumpUntilFound(tester, find.byType(ReviewScreen));
  await tester.pumpAndSettle();

  // 2. Nothing to send until a star is chosen.
  expect(sendButton().onPressed, isNull);
  await tester.tap(fourStars);
  await tester.pump();
  expect(sendButton().onPressed, isNotNull);

  // 3. A double tap sends once; no comment is needed.
  await tapVisible(tester, send, dismissKeyboard: true);
  await tester.tap(send, warnIfMissed: false);
  await pumpUntilFound(tester, find.text(l10n.reviewThanks));
  await pumpUntilAbsent(tester, find.byType(ReviewScreen));
  await pumpUntilFound(tester, find.text(l10n.reviewStatusPending));
  expect(rate, findsNothing);

  // 4. The server refuses a second review through a manual link.
  await pumpUntilAbsent(tester, find.text(l10n.reviewThanks));
  go(AppRoutes.bookingReview(completed));
  await pumpUntilFound(tester, find.byType(ReviewScreen));
  await tester.pumpAndSettle();
  await tester.tap(fourStars);
  await tester.pump();
  await tapVisible(tester, send, dismissKeyboard: true);
  await pumpUntilFound(tester, find.text(l10n.reviewAlreadySubmitted));
  expect(find.text(l10n.reviewThanks), findsNothing);

  // 5. A stay without a confirmed check-out never offers it…
  go(AppRoutes.bookingDetails(confirmed));
  await pumpUntilFound(tester, find.text(l10n.bookingStayTitle));
  await tester.pumpAndSettle();
  expect(rate, findsNothing);

  // …and a manual link is refused.
  go(AppRoutes.bookingReview(confirmed));
  await pumpUntilFound(tester, find.byType(ReviewScreen));
  await tester.pumpAndSettle();
  await tester.tap(fourStars);
  await tester.pump();
  await tapVisible(tester, send, dismissKeyboard: true);
  await pumpUntilFound(tester, find.text(l10n.reviewCheckoutNotConfirmed));
}
