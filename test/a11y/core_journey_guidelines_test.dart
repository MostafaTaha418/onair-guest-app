import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/design_system/components/on_air_primary_button.dart';
import 'package:on_air/design_system/components/property_card.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/booking/presentation/dates_screen.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/favorites/presentation/favorites_screen.dart';
import 'package:on_air/features/reviews/presentation/review_screen.dart';
import 'package:on_air/features/support/data/mock_support_server.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/booking_journey.dart';
import '../helpers/mock_app.dart';
import '../helpers/pump_until_found.dart';

/// specs/008 T040 (US3): the core journey and the other busy screens, on the
/// full mock app, in Arabic and English at the largest supported text size.
///
/// Guidelines check labels, target sizes and contrast. Reading order and what
/// is announced need the manual passes (docs/qa/g6-accessibility.md).
const _completedBooking = 'b0000000-0000-4000-8000-000000000005';

const _contrast = 'text contrast';

const _guidelines = <String, AccessibilityGuideline>{
  'Android targets 48x48': androidTapTargetGuideline,
  'iOS targets 44x44': iOSTapTargetGuideline,
  'labeled targets': labeledTapTargetGuideline,
  _contrast: textContrastGuideline,
};

/// Collects every failure, so one run lists all the screens to fix.
final class _Audit {
  _Audit(this.tester);

  final WidgetTester tester;
  final failures = <String>[];

  /// Checks the screen showing [proof], which keeps a wrong or empty screen
  /// from passing.
  ///
  /// A screen with a [gradient] background has its contrast read at a phone's
  /// height, top and bottom: the gradient stretches with the page, so a tall
  /// surface would put its text on colors no guest sees it on.
  ///
  /// [accepted] matches the texts whose contrast result is explained in
  /// docs/qa/g6-accessibility.md; each use names its row. A gradient screen
  /// applies it to the scrolled reading only.
  Future<void> call(
    String screen,
    Finder proof, {
    bool gradient = false,
    Set<Pattern> accepted = const {},
  }) async {
    await pumpUntilFound(tester, proof);
    if (!gradient) {
      await _check(screen, _guidelines.keys, accepted: accepted);
      return;
    }
    await _check(screen, _guidelines.keys.where((name) => name != _contrast));
    final tall = tester.view.physicalSize;
    tester.view.physicalSize = Size(tall.width, 800);
    await tester.pumpAndSettle();
    await _check('$screen, top', const [_contrast]);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    await _check('$screen, bottom', const [_contrast], accepted: accepted);
    tester.view.physicalSize = tall;
    await tester.pumpAndSettle();
  }

  Future<void> _check(
    String screen,
    Iterable<String> names, {
    Set<Pattern> accepted = const {},
  }) async {
    for (final name in names) {
      final result = await _guidelines[name]!.evaluate(tester);
      if (result.passed) continue;
      final controls = {
        for (final match in RegExp(
          r'label:\s+"([^"]*)"',
        ).allMatches(result.reason!))
          match[1]!,
      };
      if (name == _contrast &&
          controls.isNotEmpty &&
          controls.every(
            (control) => accepted.any(
              (pattern) => pattern.allMatches(control).isNotEmpty,
            ),
          )) {
        continue;
      }
      failures.add('[$screen] $name: ${result.reason}');
    }
    final error = tester.takeException();
    if (error != null) failures.add('[$screen] exception: $error');
  }
}

void main() {
  late Directory images;
  setUpAll(() async {
    // The shipped font: the test font's square glyphs are much wider, so they
    // clip text that fits on a phone and change what contrast is read.
    final cairo = FontLoader('Cairo');
    for (final weight in const [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      cairo.addFont(rootBundle.load('assets/fonts/cairo/Cairo-$weight.ttf'));
    }
    await cairo.load();
    // The photos ask for a cache directory before showing their error box.
    images = Directory.systemTemp.createTempSync('on_air_a11y_images');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => images.path,
        );
  });
  tearDownAll(() {
    if (images.existsSync()) images.deleteSync(recursive: true);
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    for (final theme in const [ThemeMode.light, ThemeMode.dark]) {
      final variant = '${locale.languageCode} ${theme.name}';
      final l10n = lookupAppLocalizations(locale);

      Future<(_Audit, MockAuthRepository)> boot(
        WidgetTester tester, {
        bool signedIn = true,
      }) async {
        // The narrow common width, tall enough that a whole page is checked.
        pinHostTestView(tester, physicalSize: const Size(360, 2400));
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({
          AppSettingsStore.localeKey: locale.languageCode,
          AppSettingsStore.themeModeKey: theme.name,
        });
        final auth = MockAuthRepository();
        addTearDown(auth.dispose);
        if (signedIn) {
          await auth.signInEmail(
            'legacy@onair.test',
            MockAuthRepository.legacyPassword,
          );
        }
        await bootMockApp(
          tester,
          auth: auth,
          actionRegistry: BookingActionRegistry.g5(),
          resetPreferences: false,
        );
        return (_Audit(tester), auth);
      }

      Future<void> go(WidgetTester tester, String location) async {
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      testWidgets('search to payment — $variant', (tester) async {
        final semantics = tester.ensureSemantics();
        final (audit, _) = await boot(tester);

        await go(tester, AppRoutes.search);
        await audit('search', find.text(l10n.searchDatesHint));
        await tester.tap(find.text(l10n.searchDatesHint));
        await tester.pumpAndSettle();
        await audit('search dates sheet', find.text(l10n.calendarConfirm));
        await pickThreeNights(tester, l10n);
        await tester.tap(find.text(l10n.calendarConfirm));
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(OnAirPrimaryButton, l10n.searchAction),
        );
        await tester.pumpAndSettle();
        await audit('results', find.byType(PropertyCard));

        await tester.tap(find.byType(PropertyCard).first);
        await tester.pumpAndSettle();
        await audit(
          'property details',
          find.text(l10n.bookNow),
          // A11Y-M1: the stay under the price, 12 sp in the secondary color.
          accepted: {' – '},
        );

        await tester.tap(find.text(l10n.bookNow));
        await tester.pumpAndSettle();
        await audit('dates', find.byType(DatesScreen));
        await pickThreeNights(tester, l10n);
        await audit(
          'dates picked',
          find.text(l10n.bookingNightsCount('3')),
        );

        final pay = find.byKey(const ValueKey('summary-pay'));
        await tester.tap(find.byKey(const ValueKey('dates-continue')));
        await audit('summary', pay);

        // The mock's checkout: «never answers» leaves the app verifying.
        await tapVisible(tester, pay);
        final silent = find.byKey(const ValueKey('mock-pay-silent'));
        await pumpUntilFound(tester, silent);
        await tester.tap(silent);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await audit('payment verifying', find.text(l10n.paymentVerifyingBody));
        for (var step = 0; step < 60; step++) {
          if (find.text(l10n.paymentTimeoutTitle).evaluate().isNotEmpty) break;
          await tester.pump(const Duration(seconds: 5));
        }
        await audit('payment timeout', find.text(l10n.paymentTimeoutTitle));

        expect(audit.failures, isEmpty, reason: audit.failures.join('\n'));
        semantics.dispose();
      });

      testWidgets('sign-in and the WhatsApp code — $variant', (tester) async {
        final semantics = tester.ensureSemantics();
        final (audit, auth) = await boot(tester, signedIn: false);

        await go(tester, AppRoutes.login);
        await audit(
          'sign-in',
          find.byKey(const ValueKey('social-google-button')),
          gradient: true,
          // A11Y-07: only once the link has scrolled up into the gradient.
          accepted: {l10n.authCreateAccount},
        );

        // A confirmed email without a phone: «أكّد رقمك», then the code.
        await auth.signUpEmail(
          'مستأجر تجريبي',
          'a11y@mock.onair.test',
          'Password123!',
          auth.currentTermsVersion,
        );
        await auth.verifyEmailCode(
          'a11y@mock.onair.test',
          '123456',
        );
        await tester.pumpAndSettle();
        final phone = find.byKey(const ValueKey('confirm-phone-field'));
        await audit('confirm phone', phone, gradient: true);
        await tester.enterText(phone, '01012345678');
        await tester.pump();
        await tapVisible(
          tester,
          find.byKey(const ValueKey('confirm-phone-continue')),
        );
        await audit(
          'WhatsApp code',
          find.byKey(const ValueKey('whatsapp-otp-field')),
          gradient: true,
        );

        expect(audit.failures, isEmpty, reason: audit.failures.join('\n'));
        semantics.dispose();
      });

      testWidgets('bookings, support, favorites, review — $variant', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final (audit, _) = await boot(tester);

        await go(tester, AppRoutes.bookingDetails(_completedBooking));
        await audit(
          'booking details',
          find.byKey(const ValueKey('primary-submit_review')),
        );
        await go(tester, AppRoutes.bookingReview(_completedBooking));
        await audit('review', find.byType(ReviewScreen));

        await go(
          tester,
          AppRoutes.supportCase(MockSupportServer.waitingCaseId),
        );
        await audit(
          'support case',
          find.textContaining('SC-1042'),
          // A11Y-M2: the 12 sp upload hint in the primary text color.
          accepted: {l10n.supportAttachHint(5)},
        );

        await go(tester, AppRoutes.search);
        await tester.tap(find.text(l10n.searchDatesHint));
        await tester.pumpAndSettle();
        await pickThreeNights(tester, l10n);
        await tester.tap(find.text(l10n.calendarConfirm));
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(OnAirPrimaryButton, l10n.searchAction),
        );
        await tester.pumpAndSettle();
        await pumpUntilFound(tester, find.byType(PropertyCard));
        await tester.tap(find.byTooltip(l10n.favoriteAdd).first);
        await tester.pumpAndSettle();
        await go(tester, AppRoutes.favorites);
        await tester.pumpAndSettle();
        await audit(
          'favorites',
          find.descendant(
            of: find.byType(FavoritesScreen),
            matching: find.byType(PropertyCard),
          ),
        );

        expect(audit.failures, isEmpty, reason: audit.failures.join('\n'));
        semantics.dispose();
      });
    }
  }
}
