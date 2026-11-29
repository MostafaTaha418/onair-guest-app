import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/reviews/presentation/review_cubit.dart';
import 'package:on_air/features/reviews/presentation/review_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../helpers/fake_connectivity.dart';
import '../../helpers/gated_reviews_repository.dart';

const _bookingId = 'b0000000-0000-4000-8000-000000000005';

/// T031 (US2): the review screen as a screen reader and a finger meet it.
void main() {
  late GatedReviewsRepository reviews;
  late FakeConnectivity connectivity;

  setUp(() {
    reviews = GatedReviewsRepository();
    connectivity = FakeConnectivity();
  });

  tearDown(() => connectivity.dispose());

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    // The narrowest supported width at the largest supported text.
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<ConnectivityCubit>.value(
        value: connectivity.createCubit(),
        child: MaterialApp(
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
          home: BlocProvider(
            create: (_) => ReviewCubit(reviews: reviews, bookingId: _bookingId),
            child: const ReviewScreen(bookingId: _bookingId),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder star(int value) => find.byKey(ValueKey('review-star-$value'));
  final send = find.byKey(const ValueKey('review-send'));

  /// What a screen reader says, in the order it walks the screen.
  List<String> spoken(WidgetTester tester) => [
    for (final node in tester.semantics.simulatedAccessibilityTraversal())
      [
        node.label,
        node.tooltip,
        node.hint,
      ].where((part) => part.isNotEmpty).join(' | '),
  ].where((line) => line.isNotEmpty).toList();

  for (final locale in const [Locale('ar'), Locale('en')]) {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final variant = '${locale.languageCode} ${themeMode.name}';

      testWidgets('targets, labels and text contrast — $variant', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pump(tester, locale: locale, themeMode: themeMode);
        await tester.tap(star(4));
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });
    }

    testWidgets('the five stars share one row — ${locale.languageCode}', (
      tester,
    ) async {
      await pump(tester, locale: locale);

      final tops = {
        for (var value = 1; value <= 5; value++)
          tester.getTopLeft(star(value)).dy,
      };
      expect(tops, hasLength(1));
    });

    testWidgets('read in order, from the title to send — '
        '${locale.languageCode}', (tester) async {
      final semantics = tester.ensureSemantics();
      final l10n = lookupAppLocalizations(locale);
      await pump(tester, locale: locale);
      await tester.tap(star(3));
      await tester.pumpAndSettle();

      final lines = spoken(tester);
      var last = -1;
      for (final expected in [
        l10n.reviewTitle,
        l10n.reviewPrompt,
        for (var value = 1; value <= 5; value++) l10n.reviewStarLabel(value),
        l10n.reviewCommentLabel,
        l10n.reviewSubmit,
      ]) {
        final index = lines.indexWhere(
          (line) => line.contains(expected),
          last + 1,
        );
        expect(index, greaterThan(last), reason: '$expected in $lines');
        last = index;
      }
      semantics.dispose();
    });
  }

  testWidgets('each star says it is a button and which one is chosen', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await tester.tap(star(3));
    await tester.pumpAndSettle();

    for (var value = 1; value <= 5; value++) {
      expect(
        tester.getSemantics(star(value)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSelectedState: true,
          isSelected: value == 3,
          hasTapAction: true,
        ),
      );
    }
    semantics.dispose();
  });

  testWidgets('the comment field is named, empty or filled', (tester) async {
    final semantics = tester.ensureSemantics();
    final l10n = lookupAppLocalizations(const Locale('ar'));
    await pump(tester);

    for (final typed in ['', 'المكان نضيف']) {
      await tester.enterText(find.byType(TextField), typed);
      await tester.pumpAndSettle();
      final field = tester.semantics
          .simulatedAccessibilityTraversal()
          .singleWhere((node) => node.flagsCollection.isTextField);
      expect(field.label, contains(l10n.reviewCommentLabel));
      expect(field.value, typed);
    }
    // Said once, with the field, rather than again on its own.
    expect(
      spoken(tester).where((line) => line.contains(l10n.reviewCommentLabel)),
      hasLength(1),
    );
    semantics.dispose();
  });

  testWidgets('while sending, the button keeps its name and the stars rest', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final l10n = lookupAppLocalizations(const Locale('ar'));
    await pump(tester);
    await tester.tap(star(4));
    await tester.pump();
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pump();

    expect(find.bySemanticsLabel(l10n.reviewSubmit), findsOneWidget);
    expect(
      tester.getSemantics(star(2)),
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    reviews.fail();
    await tester.pumpAndSettle();

    // The reason is announced without moving focus to it.
    expect(
      tester.getSemantics(
        find
            .ancestor(
              of: find.text(l10n.errorNoConnection),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Semantics &&
                    (widget.properties.liveRegion ?? false),
              ),
            )
            .first,
      ),
      isSemantics(isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('the keyboard leaves the field and send reachable', (
    tester,
  ) async {
    await pump(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.ensureVisible(send);
    await tester.pumpAndSettle();

    expect(tester.getBottomLeft(send).dy, lessThanOrEqualTo(900 - 320));
    expect(tester.takeException(), isNull);
  });
}
