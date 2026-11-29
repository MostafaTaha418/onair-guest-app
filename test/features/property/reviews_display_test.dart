import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:on_air/core/money/money.dart';
import 'package:on_air/core/time/date_only.dart';
import 'package:on_air/design_system/components/state_views.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/listings/domain/approved_review.dart';
import 'package:on_air/features/listings/domain/property_details.dart';
import 'package:on_air/features/property/presentation/widgets/property_reviews_section.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

ApprovedReview _review({
  String name = 'John D.',
  String? comment = 'Great location, but noisy.',
}) => ApprovedReview(
  id: 'r1',
  rating: 2,
  comment: comment,
  createdOn: DateOnly(2026, 7, 14),
  reviewerShortName: name,
);

PropertyDetails _details() => PropertyDetails(
  id: 'p1',
  title: 'شقة',
  description: '',
  propertyType: 'apartment',
  areaName: '',
  cityName: '',
  governorateName: '',
  addressText: null,
  images: const [],
  areaSqm: null,
  bedrooms: 1,
  bathrooms: 1,
  maxGuests: 2,
  amenities: const [],
  rules: const StayRules(
    checkInTime: '14:00',
    checkOutTime: '12:00',
    visitorsAllowed: false,
    maxVisitors: null,
    houseRules: null,
  ),
  policy: const PolicySummary(
    depositType: DepositType.full,
    depositPercentBp: null,
    depositAmount: null,
    freeCancellationHours: 24,
  ),
  nightlyPrice: Money(100000),
  ratingAvg: 4.6,
  reviewCount: 12,
  latestReviews: [_review()],
  termsVersion: 't1',
);

/// US3: how approved reviews are read — mixed Arabic/Latin text, screen
/// readers, the Reviews gradient and the links in both themes.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String language = 'ar',
    ThemeMode mode = ThemeMode.light,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: OnAirTheme.light,
        darkTheme: OnAirTheme.dark,
        themeMode: mode,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The horizontal centre of [part] inside the rendered line holding it.
  double centerOf(WidgetTester tester, String part) {
    final line = find.byWidgetPredicate(
      (widget) => widget is RichText && widget.text.toPlainText().contains('·'),
    );
    final paragraph = tester.renderObject<RenderParagraph>(line);
    final start = paragraph.text.toPlainText().indexOf(part);
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: start, extentOffset: start + part.length),
    );
    return boxes
            .map((box) => (box.left + box.right) / 2)
            .reduce((a, b) => a + b) /
        boxes.length;
  }

  testWidgets('an Arabic name stays before the date in English', (
    tester,
  ) async {
    await pump(
      tester,
      ReviewTile(review: _review(name: 'أحمد م.')),
      language: 'en',
    );

    expect(centerOf(tester, 'أحمد'), lessThan(centerOf(tester, '14')));
    expect(centerOf(tester, '14'), lessThan(centerOf(tester, 'July')));
  });

  testWidgets('a Latin name keeps the date together in Arabic', (
    tester,
  ) async {
    await pump(tester, ReviewTile(review: _review()));

    // Right to left: the name, then the day, then the month.
    expect(centerOf(tester, 'John'), greaterThan(centerOf(tester, '14')));
    expect(centerOf(tester, '14'), greaterThan(centerOf(tester, 'يوليو')));
  });

  for (final (language, comment, direction) in [
    ('ar', 'Great location, but noisy.', TextDirection.ltr),
    ('en', 'المكان نظيف وقريب من البحر.', TextDirection.rtl),
  ]) {
    testWidgets('a comment reads in its own direction ($language app)', (
      tester,
    ) async {
      await pump(
        tester,
        ReviewTile(review: _review(comment: comment)),
        language: language,
      );

      expect(
        tester.widget<Text>(find.text(comment)).textDirection,
        direction,
      );
    });
  }

  testWidgets('a comment with no letters follows the app', (tester) async {
    await pump(tester, ReviewTile(review: _review(comment: '10/10 👍')));

    expect(tester.widget<Text>(find.text('10/10 👍')).textDirection, isNull);
  });

  testWidgets('the stars are announced as one rating', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, ReviewTile(review: _review()));
    final l10n = lookupAppLocalizations(const Locale('ar'));

    expect(
      find.bySemanticsLabel(RegExp(l10n.reviewStarLabel(2))),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('the section sits on the Reviews gradient', (tester) async {
    await pump(tester, PropertyReviewsSection(details: _details()));
    final colors = tester.element(find.byType(PropertyReviewsSection)).colors;

    final gradients = [
      for (final box in tester.widgetList<Container>(
        find.descendant(
          of: find.byType(PropertyReviewsSection),
          matching: find.byType(Container),
        ),
      ))
        if (box.decoration case BoxDecoration(:final gradient?)) gradient,
    ];
    expect(gradients, [colors.gradient('reviews')]);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the review links use the accent color ($mode)', (
      tester,
    ) async {
      await pump(
        tester,
        Column(
          children: [
            PropertyReviewsSection(details: _details()),
            ErrorView(message: 'x', onRetry: () {}),
          ],
        ),
        mode: mode,
      );
      final l10n = lookupAppLocalizations(const Locale('ar'));
      final accent = tester
          .element(find.byType(PropertyReviewsSection))
          .colors['textAccent'];

      for (final label in [l10n.reviewsSeeAll, l10n.retry]) {
        final text = tester.element(find.text(label));
        expect(DefaultTextStyle.of(text).style.color, accent, reason: label);
      }
    });
  }
}
