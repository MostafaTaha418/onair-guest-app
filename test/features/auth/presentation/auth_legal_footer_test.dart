import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/config/app_config.dart';
import 'package:on_air/core/config/legal_pages.dart';
import 'package:on_air/core/payments/in_app_browser.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/auth/presentation/login_screen.dart';
import 'package:on_air/features/auth/presentation/register_screen.dart';

import '../../../helpers/fake_app_config_repository.dart';
import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_in_app_browser.dart';
import '../../../helpers/pump_app.dart';

final class _SlowBrowser implements InAppBrowser {
  int calls = 0;
  final done = <Uri>[];

  @override
  Future<void> open(Uri url, {required String bookingId}) async {
    calls++;
    await Future<void>.delayed(const Duration(seconds: 1));
    done.add(url);
  }
}

final class _FailingBrowser implements InAppBrowser {
  @override
  Future<void> open(Uri url, {required String bookingId}) =>
      Future<void>.error(StateError('no browser'));
}

/// The footer's text with the non-breaking spaces of the link labels as plain
/// spaces.
Finder _footerText(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.key == null &&
      widget.text.toPlainText().replaceAll(' ', ' ') == text,
  description: 'footer text "$text"',
);

TextSpan _span(WidgetTester tester, String label) {
  final text = tester.widget<RichText>(
    find.descendant(
      of: find.byKey(const ValueKey('auth-legal-footer')),
      matching: find.byType(RichText),
    ),
  );
  TextSpan? found;
  text.text.visitChildren((span) {
    if (span is TextSpan && span.text?.replaceAll(' ', ' ') == label) {
      found = span;
    }
    return true;
  });
  return found!;
}

/// A tall phone so the whole page (and the footer sliver) is built.
void _tall(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(400, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  late FakeAuthRepository auth;
  late FakeAppConfigRepository config;

  setUp(() {
    auth = FakeAuthRepository();
    config = FakeAppConfigRepository(
      const AppConfig(
        minSupportedBuildAndroid: 1,
        minSupportedBuildIos: 1,
        supportPhone: '+201000000000',
        currentTermsVersion: 'v1',
      ),
    );
  });

  test('LegalPages point at the website pages per language', () {
    expect(LegalPages.terms('ar').toString(), 'https://on-air.website/terms/');
    expect(
      LegalPages.privacy('ar').toString(),
      'https://on-air.website/privacy/',
    );
    expect(
      LegalPages.terms('en').toString(),
      'https://on-air.website/en/terms/',
    );
    expect(
      LegalPages.privacy('en').toString(),
      'https://on-air.website/en/privacy/',
    );
  });

  for (final (name, screen) in [
    ('sign in', const LoginScreen()),
    ('register', const RegisterScreen()),
  ]) {
    testWidgets('$name shows the Arabic consent line with blue links', (
      tester,
    ) async {
      _tall(tester);
      await tester.pumpOnAirApp(
        screen,
        authRepository: auth,
        appConfigRepository: config,
      );
      expect(
        _footerText(
          'بتسجيلك في التطبيق أنت توافق على الشروط والأحكام وسياسة الخصوصية',
        ),
        findsOneWidget,
      );
      final colors = tester.element(find.byType(Scaffold).first).colors;
      for (final label in ['الشروط والأحكام', 'سياسة الخصوصية']) {
        final span = _span(tester, label);
        expect(span.style!.color, colors['textAccent']);
        expect(span.recognizer, isA<TapGestureRecognizer>());
      }
      // Small: 11sp, well under the 14–16sp body text.
      expect(_span(tester, 'الشروط والأحكام').style!.fontSize, 11);
    });

    testWidgets('$name shows the English consent line', (tester) async {
      _tall(tester);
      await tester.pumpOnAirApp(
        screen,
        authRepository: auth,
        appConfigRepository: config,
        locale: const Locale('en'),
      );
      expect(
        _footerText(
          'By signing up, you agree to the Terms and Conditions and the Privacy Policy',
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('the terms link opens the Arabic then the English page', (
    tester,
  ) async {
    _tall(tester);
    final browser = FakeInAppBrowser();
    await tester.pumpOnAirApp(
      const LoginScreen(),
      authRepository: auth,
      appConfigRepository: config,
      inAppBrowser: browser,
    );
    (_span(tester, 'الشروط والأحكام').recognizer! as TapGestureRecognizer)
        .onTap!();
    await tester.pump();
    (_span(tester, 'سياسة الخصوصية').recognizer! as TapGestureRecognizer)
        .onTap!();
    await tester.pump();
    expect(browser.opened.map((e) => e.url.toString()), [
      'https://on-air.website/terms/',
      'https://on-air.website/privacy/',
    ]);

    final english = FakeInAppBrowser();
    await tester.pumpOnAirApp(
      const RegisterScreen(),
      authRepository: auth,
      appConfigRepository: config,
      locale: const Locale('en'),
      inAppBrowser: english,
    );
    (_span(tester, 'Terms and Conditions').recognizer! as TapGestureRecognizer)
        .onTap!();
    await tester.pump();
    (_span(tester, 'Privacy Policy').recognizer! as TapGestureRecognizer)
        .onTap!();
    await tester.pump();
    expect(english.opened.map((e) => e.url.toString()), [
      'https://on-air.website/en/terms/',
      'https://on-air.website/en/privacy/',
    ]);
  });

  testWidgets('rapid taps open the page once', (tester) async {
    _tall(tester);
    final browser = _SlowBrowser();
    await tester.pumpOnAirApp(
      const LoginScreen(),
      authRepository: auth,
      appConfigRepository: config,
      inAppBrowser: browser,
    );
    final terms =
        _span(tester, 'الشروط والأحكام').recognizer! as TapGestureRecognizer;
    terms.onTap!();
    terms.onTap!();
    (_span(tester, 'سياسة الخصوصية').recognizer! as TapGestureRecognizer)
        .onTap!();
    await tester.pump(const Duration(seconds: 2));
    expect(browser.calls, 1);
    // Free again once the first open finished.
    terms.onTap!();
    await tester.pump(const Duration(seconds: 2));
    expect(browser.calls, 2);
  });

  testWidgets('a browser failure shows a message and keeps the screen', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpOnAirApp(
      const LoginScreen(),
      authRepository: auth,
      appConfigRepository: config,
      inAppBrowser: _FailingBrowser(),
    );
    (_span(tester, 'الشروط والأحكام').recognizer! as TapGestureRecognizer)
        .onTap!();
    await tester.pump();
    await tester.pump();
    expect(find.text('مقدرناش نفتح الصفحة. جرّب تاني.'), findsOneWidget);
  });

  testWidgets('both links are tappable for screen readers', (tester) async {
    _tall(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpOnAirApp(
      const LoginScreen(),
      authRepository: auth,
      appConfigRepository: config,
    );
    final root = tester.getSemantics(
      find.byKey(const ValueKey('auth-legal-footer')),
    );
    final tappable = <String>[];
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.hasAction(SemanticsAction.tap)) {
        tappable.add(data.label.replaceAll(' ', ' '));
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(root);
    expect(tappable, ['الشروط والأحكام', 'سياسة الخصوصية']);
    handle.dispose();
  });

  for (final (name, scale, keyboard) in [
    ('2.0x text', 2.0, 0.0),
    ('1.3x text with the keyboard open', 1.3, 300.0),
  ]) {
    for (final (screenName, screen) in [
      ('sign in', const LoginScreen()),
      ('register', const RegisterScreen()),
    ]) {
      testWidgets('$screenName at $name on 320x640 does not overflow and '
          'reaches the footer', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpOnAirApp(
          MediaQuery(
            data: MediaQueryData(
              size: const Size(320, 640),
              textScaler: TextScaler.linear(scale),
              viewInsets: EdgeInsets.only(bottom: keyboard),
            ),
            child: screen,
          ),
          authRepository: auth,
          appConfigRepository: config,
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('auth-legal-footer')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.byKey(const ValueKey('auth-legal-footer')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
