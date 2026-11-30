import 'dart:io';
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/core/config/mock_backend.dart';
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

/// A finished stay with receipts and damage claims.
const _claimsBooking = 'b0000000-0000-4000-8000-000000000025';

/// A stay paid partly in cash: its receipt opens from the payment row.
const _receiptBooking = 'b0000000-0000-4000-8000-000000000022';

const _contrast = 'text contrast';
const _androidTargets = 'Android targets 48x48';

const _guidelines = <String, AccessibilityGuideline>{
  _androidTargets: androidTapTargetGuideline,
  'iOS targets 44x44': iOSTapTargetGuideline,
  'labeled targets': labeledTapTargetGuideline,
  _contrast: textContrastGuideline,
};

/// Contrast results explained in docs/qa/g6-accessibility.md, by text. Any
/// other text that fails contrast fails the test.
List<Pattern> _explained(AppLocalizations l10n) {
  Pattern exactly(String text) => RegExp('^${RegExp.escape(text)}\$');
  final locale = l10n.localeName;
  return [
    // A11Y-07: the sign-in link once scrolled up into the gradient.
    exactly(l10n.authCreateAccount),
    // A11Y-09: the warning colors of the design tokens.
    exactly(l10n.unfinishedPaymentBanner),
    exactly(l10n.unfinishedPaymentOpen),
    exactly(l10n.supportStatusWaitingUser),
    // A11Y-10: the home greeting on the header gradient.
    exactly(l10n.homeHello),
    exactly('Legacy Guest'),
    // A11Y-11: the weekday headers of the search and details calendars.
    for (var day = 0; day < 7; day++)
      exactly(DateFormat.E(locale).format(DateTime.utc(2026, 11, 7 + day))),
    // A11Y-M: small or short text the guideline reads as gray; the real
    // colors pass.
    ' – ',
    exactly(l10n.supportAttachHint(5)),
    exactly(l10n.supportHeroBody),
    exactly(l10n.authOr),
    exactly(l10n.authFieldRequired),
    exactly(l10n.home),
    exactly(l10n.bookings),
    exactly(l10n.account),
    RegExp('^${RegExp.escape(l10n.notifications)}'),
    RegExp(r'^\d$'),
  ];
}

/// Collects every failure, so one run lists all the screens to fix.
final class _Audit {
  _Audit(this.tester, this.explained);

  final WidgetTester tester;
  final List<Pattern> explained;
  final failures = <String>[];

  /// Checks the screen showing [proof], which keeps a wrong or empty screen
  /// from passing.
  ///
  /// A screen with a [gradient] background has its contrast read at a phone's
  /// height, top and bottom: the gradient stretches with the page, so a tall
  /// surface would put its text on colors no guest sees it on.
  ///
  /// A calendar with [narrowDays] gives each of its seven columns less than
  /// 48 dp at this width (A11Y-12); the 44 dp guideline still applies.
  Future<void> call(
    String screen,
    Finder proof, {
    bool gradient = false,
    bool narrowDays = false,
  }) async {
    await pumpUntilFound(tester, proof);
    if (!gradient) {
      await _check(
        screen,
        _guidelines.keys.where(
          (name) => !narrowDays || name != _androidTargets,
        ),
      );
      return;
    }
    await _check(screen, _guidelines.keys.where((name) => name != _contrast));
    final tall = tester.view.physicalSize;
    tester.view.physicalSize = Size(tall.width, 800);
    await tester.pumpAndSettle();
    await _check('$screen, top', const [_contrast]);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    await _check('$screen, bottom', const [_contrast]);
    tester.view.physicalSize = tall;
    await tester.pumpAndSettle();
  }

  Future<void> _check(String screen, Iterable<String> names) async {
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
            (control) => explained.any(
              (pattern) => pattern.allMatches(control).isNotEmpty,
            ),
          )) {
        continue;
      }
      failures.add('[$screen] $name: ${result.reason}');
    }
    for (final problem in _spoken()) {
      final line = '[$screen] spoken: $problem';
      if (!failures.contains(line)) failures.add(line);
    }
    final error = tester.takeException();
    if (error != null) failures.add('[$screen] exception: $error');
  }

  /// What the guidelines miss and the device pass found: a button a reader
  /// cannot press, a phrase said twice, and a field with no name of its own.
  Iterable<String> _spoken() sync* {
    for (final node in tester.semantics.simulatedAccessibilityTraversal()) {
      final data = node.getSemanticsData();
      final flags = data.flagsCollection;
      final label = data.label;
      if (flags.isButton &&
          flags.isEnabled != Tristate.isFalse &&
          !data.hasAction(SemanticsAction.tap)) {
        yield 'button without a press: "$label"';
      }
      final phrases = [
        for (final phrase in label.split(RegExp(r'\n|, ')))
          if (phrase.trim().isNotEmpty) phrase.trim(),
      ];
      if (phrases.toSet().length != phrases.length) {
        yield 'said twice: "$label"';
      }
      if (flags.isTextField) {
        if (label.isEmpty && data.hint.isEmpty) {
          yield 'field without a name';
        } else if (label.split('\n').length > 2) {
          // A name and an error at most: more is the screen's own text.
          yield 'field named with other text: "$label"';
        }
      }
    }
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
          includeG3Fixtures: true,
          resetPreferences: false,
        );
        return (_Audit(tester, _explained(l10n)), auth);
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
        );

        await tester.tap(find.text(l10n.bookNow));
        await tester.pumpAndSettle();
        await audit('dates', find.byType(DatesScreen), narrowDays: true);
        await pickThreeNights(tester, l10n);
        await audit(
          'dates picked',
          find.text(l10n.bookingNightsCount('3')),
          narrowDays: true,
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
        final (audit, _) = await boot(tester, signedIn: false);

        await go(tester, AppRoutes.login);
        await pumpUntilFound(
          tester,
          find.byKey(const ValueKey('social-google-button')),
        );
        // Not «or, continue with Google»: the divider is not its name.
        expect(
          find.bySemanticsLabel(l10n.authContinueWithGoogle),
          findsOneWidget,
        );
        await audit(
          'sign-in',
          find.byKey(const ValueKey('social-google-button')),
          gradient: true,
        );

        await tapVisible(
          tester,
          find.byKey(const ValueKey('email-submit-button')),
        );
        await tester.pumpAndSettle();
        await audit(
          'sign-in errors',
          find.text(l10n.authFieldRequired),
          gradient: true,
        );

        // A new account: the email code, then «أكّد رقمك».
        await tapVisible(tester, find.text(l10n.authCreateAccount));
        await tester.pumpAndSettle();
        Future<void> fill(String key, String value) async {
          final field = find.byKey(ValueKey(key));
          await tester.ensureVisible(field);
          await tester.enterText(field, value);
        }

        await fill('email-name-field', 'مستأجر تجريبي');
        await fill('email-field', 'a11y@mock.onair.test');
        await fill('password-field', 'Password123!');
        await tapVisible(
          tester,
          find.byKey(const ValueKey('email-terms-checkbox')),
        );
        await tapVisible(
          tester,
          find.byKey(const ValueKey('email-submit-button')),
        );
        await tester.pumpAndSettle();
        await audit(
          'email code',
          find.byKey(const ValueKey('otp-field')),
          gradient: true,
        );
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey('otp-field')),
            matching: find.byType(TextField),
          ),
          MockBackend.verificationCode,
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

        await audit(
          'home',
          find.byKey(const ValueKey('home-search-box')),
          gradient: true,
        );
        await go(tester, AppRoutes.bookings);
        await audit('bookings', find.text(l10n.bookingsTabPast));
        // A card says its stay.
        expect(find.bySemanticsLabel(RegExp(' – ')), findsWidgets);
        await go(tester, AppRoutes.bookingDetails(_claimsBooking));
        await audit('booking with claims', find.text('OA-G3025'));
        // Leave the details route first, so the next booking loads.
        await go(tester, AppRoutes.account);
        await go(tester, AppRoutes.bookingDetails(_receiptBooking));
        await audit('booking with a receipt', find.text('OA-G3022'));
        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape(l10n.receiptShow))),
          findsOneWidget,
        );
        await go(tester, AppRoutes.supportFaq);
        await audit('support questions', find.text(l10n.supportCall));
        await go(tester, AppRoutes.account);
        await audit('account', find.text(l10n.accountCrashReports));
        await go(tester, AppRoutes.support);
        await audit('support', find.textContaining('SC-1042'));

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
