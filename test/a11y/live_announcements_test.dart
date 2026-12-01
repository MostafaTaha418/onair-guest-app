import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/config/app_config.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/core/time/countdown.dart';
import 'package:on_air/core/time/stay_range.dart';
import 'package:on_air/design_system/components/booking_flow_kit.dart';
import 'package:on_air/design_system/components/countdown_text.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/booking/presentation/payment_attempt_cubit.dart';
import 'package:on_air/features/booking/presentation/payment_return_screen.dart';
import 'package:on_air/features/booking/presentation/payment_verification_cubit.dart';
import 'package:on_air/features/bookings/data/mock_booking_server.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../helpers/fake_app_config_repository.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_booking_backend.dart';
import '../helpers/fake_connectivity.dart';
import '../helpers/fake_in_app_browser.dart';
import '../helpers/pump_app.dart';

/// specs/008 T041 (US3): changes a guest cannot see are announced without
/// moving focus. Both screen readers announce a live region when it appears
/// or its text changes.
Finder _liveRegionAround(Finder finder) => find.ancestor(
  of: finder,
  matching: find.byWidgetPredicate(
    (widget) => widget is Semantics && (widget.properties.liveRegion ?? false),
  ),
);

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    await initializeDateFormatting('ar');
    l10n = await AppLocalizations.delegate.load(const Locale('ar'));
    CairoTime.initialize();
  });

  group('payment verification', () {
    const propertyId = '00000000-0000-4000-8000-00000000001f';
    late FakeBookingBackend backend;
    late FakeConnectivity connectivity;
    late PaymentAttemptCubit attempts;

    setUp(() {
      backend = FakeBookingBackend(includeG3Fixtures: true);
      connectivity = FakeConnectivity();
      attempts = PaymentAttemptCubit(
        flow: backend.server,
        store: backend.paymentAttempts,
        browser: FakeInAppBrowser.new,
        logger: AppLogger(sink: (_) {}),
      );
    });

    tearDown(() async {
      await attempts.close();
      backend.dispose();
      connectivity.dispose();
    });

    // A null result: the server never answers and the wait times out.
    for (final (name, result, title) in [
      (
        'success',
        MockPaymentResult.success,
        (AppLocalizations l) => l.paymentSuccessTitle,
      ),
      (
        'failure',
        MockPaymentResult.failure,
        (AppLocalizations l) => l.paymentFailedTitle,
      ),
      ('timeout', null, (AppLocalizations l) => l.paymentTimeoutTitle),
    ]) {
      testWidgets('verifying → $name is announced', (tester) async {
        final semantics = tester.ensureSemantics();
        final quote = await backend.server.quote(
          propertyId: propertyId,
          stay: StayRange(
            CairoTime.today().addDays(20),
            CairoTime.today().addDays(23),
          ),
          guests: 2,
          termsHash: 'mock-terms-1',
        );
        final session = await backend.server.startPayment(
          quoteId: quote.quoteId,
          termsHash: 'mock-terms-1',
          attemptKey: 'attempt-announce-$name'.padRight(36, '0'),
        );
        await backend.server.completePayment(
          session.bookingId,
          MockPaymentResult.silent,
        );
        await tester.pumpOnAirApp(
          const SizedBox.shrink(),
          routerConfig: GoRouter(
            initialLocation: AppRoutes.paymentReturn(
              bookingId: session.bookingId,
            ),
            routes: [
              GoRoute(
                path: AppRoutes.paymentReturnPath,
                builder: (_, _) => RepositoryProvider.value(
                  // Short, so the unanswered wait ends within the test.
                  value: const PaymentVerificationBackoff([
                    Duration(seconds: 2),
                    Duration(seconds: 2),
                  ]),
                  child: BlocProvider<PaymentAttemptCubit>.value(
                    value: attempts,
                    child: PaymentReturnScreen(
                      bookingIdFromLink: session.bookingId,
                    ),
                  ),
                ),
              ),
            ],
          ),
          authRepository: FakeAuthRepository(),
          appConfigRepository: FakeAppConfigRepository(
            const AppConfig(
              minSupportedBuildAndroid: 1,
              minSupportedBuildIos: 1,
              supportPhone: '+201000000000',
              currentTermsVersion: 'mock-terms-1',
            ),
          ),
          bookingBackend: backend,
          connectivityCubit: connectivity.createCubit(),
        );
        await tester.pump();
        expect(find.text(l10n.paymentVerifyingBody), findsOneWidget);

        if (result != null) {
          await backend.server.completePayment(session.bookingId, result);
        }
        for (var step = 0; step < 20; step++) {
          if (find.text(title(l10n)).evaluate().isNotEmpty) break;
          await tester.pump(const Duration(seconds: 1));
        }

        // The wait's title leaves with the wait.
        expect(find.text(l10n.paymentVerifying), findsNothing);
        expect(_liveRegionAround(find.text(title(l10n))), findsOneWidget);
        expect(
          tester.getSemantics(find.text(title(l10n))),
          isSemantics(isLiveRegion: true),
        );
        semantics.dispose();
      });
    }
  });

  testWidgets('a countdown announces its end, not its ticks', (tester) async {
    final semantics = tester.ensureSemantics();
    final ticks = StreamController<Duration>();
    addTearDown(ticks.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: OnAirTheme.light,
        home: Scaffold(
          body: CountdownText(
            remaining: ticks.stream,
            format: Countdown.format,
          ),
        ),
      ),
    );

    ticks.add(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSemantics(find.text('0:02')),
      isSemantics(isLiveRegion: false),
    );

    ticks.add(Duration.zero);
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSemantics(find.text('0:00')),
      isSemantics(isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('the shared snack bar is announced', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: OnAirTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showFlowSnack(context, 'تم نسخ الكود'),
              child: const Text('copy'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('copy'));
    await tester.pumpAndSettle();

    expect(_liveRegionAround(find.text('تم نسخ الكود')), findsOneWidget);
    semantics.dispose();
  });
}
