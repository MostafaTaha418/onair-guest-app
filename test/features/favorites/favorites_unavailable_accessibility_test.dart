import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/design_system/components/favorite_button.dart';
import 'package:on_air/design_system/components/unavailable_property_card.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// T031 (US1): the dimmed card as a screen reader and a finger meet it.
void main() {
  var removed = 0;

  setUp(() => removed = 0);

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    ThemeMode themeMode = ThemeMode.light,
    bool busy = false,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final l10n = lookupAppLocalizations(locale);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: OnAirTheme.light,
        darkTheme: OnAirTheme.dark,
        themeMode: themeMode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Align(
              alignment: Alignment.topCenter,
              child: UnavailablePropertyCard(
                label: l10n.favoritesUnavailable,
                busy: busy,
                onRemove: () => removed++,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final locale in const [Locale('ar'), Locale('en')]) {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('targets, labels and text contrast — '
          '${locale.languageCode} ${themeMode.name}', (tester) async {
        final semantics = tester.ensureSemantics();
        await pump(tester, locale: locale, themeMode: themeMode);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });
    }

    testWidgets('says it is unavailable, then offers removal only — '
        '${locale.languageCode}', (tester) async {
      final semantics = tester.ensureSemantics();
      final l10n = lookupAppLocalizations(locale);
      await pump(tester, locale: locale);

      final nodes = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty || node.tooltip.isNotEmpty) node,
      ];
      expect(
        [for (final node in nodes) '${node.label}${node.tooltip}'],
        [l10n.favoritesUnavailable, l10n.favoriteRemove],
      );
      expect(nodes.first, isSemantics(hasTapAction: false));
      expect(
        nodes.last,
        isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
      );

      // The heart sits at the reading end of the card.
      final heart = tester.getCenter(find.byType(FavoriteButton)).dx;
      final label = tester.getCenter(find.text(l10n.favoritesUnavailable)).dx;
      expect(heart < label, locale.languageCode == 'ar');

      await tester.tap(find.byTooltip(l10n.favoriteRemove));
      expect(removed, 1);
      semantics.dispose();
    });
  }

  testWidgets('a removal in flight is announced as disabled', (tester) async {
    final semantics = tester.ensureSemantics();
    final l10n = lookupAppLocalizations(const Locale('ar'));
    await pump(tester, busy: true);

    expect(
      tester.getSemantics(find.byTooltip(l10n.favoriteRemove)),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    await tester.tap(find.byType(FavoriteButton), warnIfMissed: false);
    expect(removed, 0);
    semantics.dispose();
  });
}
