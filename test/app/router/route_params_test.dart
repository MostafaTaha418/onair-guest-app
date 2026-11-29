import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/config/mock_backend.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/booking/presentation/dates_screen.dart';
import 'package:on_air/features/booking/presentation/summary_screen.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/presentation/booking_details_cubit.dart';
import 'package:on_air/features/bookings/presentation/booking_details_screen.dart';
import 'package:on_air/features/property/presentation/gallery_screen.dart';
import 'package:on_air/features/property/presentation/property_cubit.dart';
import 'package:on_air/features/property/presentation/property_screen.dart';
import 'package:on_air/features/stay/presentation/cancellation/cancellation_cubit.dart';
import 'package:on_air/features/stay/presentation/cancellation/cancellation_screen.dart';
import 'package:on_air/features/stay/presentation/cash/cash_confirm_cubit.dart';
import 'package:on_air/features/stay/presentation/cash/cash_confirm_screen.dart';
import 'package:on_air/features/stay/presentation/cash/cash_receipt_cubit.dart';
import 'package:on_air/features/stay/presentation/cash/cash_receipt_screen.dart';
import 'package:on_air/features/stay/presentation/claims/damage_claim_cubit.dart';
import 'package:on_air/features/stay/presentation/claims/damage_claim_resolver_screen.dart';
import 'package:on_air/features/stay/presentation/claims/damage_claim_screen.dart';
import 'package:on_air/features/stay/presentation/remaining_payment/remaining_payment_cubit.dart';
import 'package:on_air/features/stay/presentation/remaining_payment/remaining_payment_screen.dart';
import 'package:on_air/features/support/presentation/case/case_details_cubit.dart';
import 'package:on_air/features/support/presentation/case/case_details_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../helpers/fake_booking_backend.dart';
import '../../helpers/mock_app.dart';
import '../../helpers/pump_until_found.dart';

/// `go` between two locations of one route pattern reuses the page, so the
/// screen must be rebuilt from the new path parameters (a share link tapped
/// while another apartment is open).
void main() {
  // Mock fixtures: the first apartment has 26 reviews, the second has none.
  const reviewed = '00000000-0000-4000-8000-00000000001f';
  const unreviewed = '00000000-0000-4000-8000-000000000020';
  // Bookings whose fixture actions keep their screen open.
  const payable = 'b0000000-0000-4000-8000-000000000020';
  const cashPaid = 'b0000000-0000-4000-8000-000000000022';
  const cashPayment = 'c0000000-0000-4000-8000-000000000222';
  // Any valid IDs do elsewhere: only their identity matters.
  const first = 'b0000000-0000-4000-8000-000000000001';
  const second = 'b0000000-0000-4000-8000-000000000002';
  final l10n = lookupAppLocalizations(const Locale('ar'));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<GoRouter> boot(WidgetTester tester, {bool signedIn = false}) async {
    pinHostTestView(tester, physicalSize: const Size(800, 4000));
    final auth = MockAuthRepository();
    addTearDown(auth.dispose);
    if (signedIn) {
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
      auth.activatePhone(
        userId: auth.account!.id,
        phoneE164: '+201000000001',
      );
    }
    await bootMockApp(
      tester,
      auth: auth,
      backend: FakeBookingBackend(
        includeG3Fixtures: true,
        actionRegistry: BookingActionRegistry.g3(),
      ),
    );
    return GoRouter.of(tester.element(find.byType(Scaffold).first));
  }

  Future<void> open(
    WidgetTester tester,
    GoRouter router,
    String location,
  ) async {
    router.go(location);
    await settle(tester);
  }

  testWidgets('go to another apartment shows that apartment', (tester) async {
    final router = await boot(tester);
    final reviewedCount = find.textContaining('26 تقييم');

    await open(tester, router, AppRoutes.property(reviewed));
    expect(reviewedCount, findsWidgets);

    await open(tester, router, AppRoutes.property(unreviewed));
    expect(reviewedCount, findsNothing);
    expect(find.text(l10n.reviewsNone), findsOneWidget);
    final cubit = tester
        .element(find.byType(PropertyScreen))
        .read<PropertyCubit>();
    expect((cubit.state as PropertyReady).details.id, unreviewed);
  });

  testWidgets('go to another apartment reviews shows its reviews', (
    tester,
  ) async {
    final router = await boot(tester);

    await open(tester, router, AppRoutes.propertyReviews(reviewed));
    expect(find.text(l10n.reviewsNone), findsNothing);

    await open(tester, router, AppRoutes.propertyReviews(unreviewed));
    expect(find.text(l10n.reviewsNone), findsOneWidget);
  });

  testWidgets('go to another apartment gallery starts it afresh', (
    tester,
  ) async {
    final router = await boot(tester);

    await open(tester, router, AppRoutes.propertyGallery(reviewed));
    final before = tester.state(find.byType(GalleryScreen));

    await open(tester, router, AppRoutes.propertyGallery(unreviewed));
    expect(tester.state(find.byType(GalleryScreen)), isNot(same(before)));
  });

  testWidgets('go to another apartment booking drops the old screen state', (
    tester,
  ) async {
    final router = await boot(tester, signedIn: true);

    await open(tester, router, AppRoutes.bookingEntry(reviewed));
    final dates = tester.state(find.byType(DatesScreen));
    await open(tester, router, AppRoutes.bookingEntry(unreviewed));
    expect(tester.state(find.byType(DatesScreen)), isNot(same(dates)));

    await open(tester, router, AppRoutes.bookingSummary(reviewed));
    final summary = tester.element(find.byType(SummaryScreen));
    await open(tester, router, AppRoutes.bookingSummary(unreviewed));
    expect(tester.element(find.byType(SummaryScreen)), isNot(same(summary)));
  });

  /// Opens [from] then [to] and expects no screen to still be served by the
  /// first location's cubit. [to] may redirect away, so [S] may be gone.
  void expectFreshCubit<S extends Widget, C extends Cubit<Object?>>(
    String name, {
    required String from,
    required String to,
  }) {
    testWidgets('go to another $name drops the old cubit', (tester) async {
      final router = await boot(tester, signedIn: true);

      await open(tester, router, from);
      final before = tester.element(find.byType(S)).read<C>();

      await open(tester, router, to);
      expect(
        find.byType(S).evaluate().map((element) => element.read<C>()),
        isNot(contains(same(before))),
      );
    });
  }

  expectFreshCubit<BookingDetailsScreen, BookingDetailsCubit>(
    'booking',
    from: AppRoutes.bookingDetails(first),
    to: AppRoutes.bookingDetails(second),
  );
  expectFreshCubit<RemainingPaymentScreen, RemainingPaymentCubit>(
    'remaining payment',
    from: AppRoutes.remainingPayment(payable),
    to: AppRoutes.remainingPayment(second),
  );
  expectFreshCubit<CashConfirmScreen, CashConfirmCubit>(
    'cash confirmation',
    from: AppRoutes.cashConfirm(payable),
    to: AppRoutes.cashConfirm(second),
  );
  expectFreshCubit<CashReceiptScreen, CashReceiptCubit>(
    'receipt of the same booking',
    from: AppRoutes.receipt(cashPaid, cashPayment),
    to: AppRoutes.receipt(cashPaid, second),
  );
  expectFreshCubit<CancellationScreen, CancellationCubit>(
    'cancellation',
    from: AppRoutes.cancelBooking(first),
    to: AppRoutes.cancelBooking(second),
  );
  expectFreshCubit<DamageClaimScreen, DamageClaimCubit>(
    'damage claim of the same booking',
    from: AppRoutes.damageClaim(first, payable),
    to: AppRoutes.damageClaim(first, second),
  );
  expectFreshCubit<CaseDetailsScreen, CaseDetailsCubit>(
    'support case',
    from: AppRoutes.supportCase(first),
    to: AppRoutes.supportCase(second),
  );

  testWidgets('go to another damage claim link resolves it again', (
    tester,
  ) async {
    final router = await boot(tester, signedIn: true);

    await open(tester, router, AppRoutes.damageClaimResolver(first));
    final before = tester.state(find.byType(DamageClaimResolverScreen));

    await open(tester, router, AppRoutes.damageClaimResolver(second));
    expect(
      tester.state(find.byType(DamageClaimResolverScreen)),
      isNot(same(before)),
    );
  });

  testWidgets('a query change on the same booking keeps its cubit', (
    tester,
  ) async {
    final router = await boot(tester, signedIn: true);
    BookingDetailsCubit cubit() => tester
        .element(find.byType(BookingDetailsScreen))
        .read<BookingDetailsCubit>();

    await open(tester, router, AppRoutes.bookingDetails(first));
    final before = cubit();

    await open(
      tester,
      router,
      AppRoutes.bookingDetailsFocus(first, 'payments'),
    );
    expect(cubit(), same(before));
  });
}
