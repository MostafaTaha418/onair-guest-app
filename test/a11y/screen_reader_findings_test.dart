import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:on_air/core/time/date_only.dart';
import 'package:on_air/core/time/relative_time.dart';
import 'package:on_air/design_system/components/countdown_text.dart';
import 'package:on_air/design_system/components/counter_stepper.dart';
import 'package:on_air/design_system/components/faq_tile.dart';
import 'package:on_air/design_system/components/info_banner.dart';
import 'package:on_air/design_system/components/message_bubble.dart';
import 'package:on_air/design_system/components/notice_card.dart';
import 'package:on_air/design_system/components/on_air_confirm_dialog.dart';
import 'package:on_air/design_system/components/on_air_text_field.dart';
import 'package:on_air/design_system/components/range_calendar.dart';
import 'package:on_air/design_system/components/status_chip.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/on_air_colors.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// specs/008 T046: one guard per problem the TalkBack walk found on the phone
/// (docs/qa/g6-accessibility.md, A11Y-25 on).
Widget _app(Widget child, {bool supportsAnnounce = false}) => MaterialApp(
  theme: OnAirTheme.light,
  locale: const Locale('ar'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  // Android does not support announcements; iOS does.
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(supportsAnnounce: supportsAnnounce),
    child: app!,
  ),
  home: Scaffold(body: child),
);

List<SemanticsData> _nodes(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.getSemanticsData(),
];

SemanticsData _field(WidgetTester tester) =>
    _nodes(tester).singleWhere((node) => node.flagsCollection.isTextField);

void main() {
  late AppLocalizations ar;

  setUpAll(() async {
    await initializeDateFormatting('ar');
    ar = await AppLocalizations.delegate.load(const Locale('ar'));
  });

  group('text fields', () {
    testWidgets('a filled field keeps its name (A11Y-33)', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          OnAirTextField(controller: controller, label: 'البريد', pill: true),
        ),
      );
      expect(_field(tester).label, 'البريد');

      await tester.enterText(find.byType(TextField), 'guest@onair.test');
      await tester.pumpAndSettle();
      expect(_field(tester).label, 'البريد');
      expect(_field(tester).value, 'guest@onair.test');
      handle.dispose();
    });

    testWidgets('an error is said once (A11Y-26)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(const OnAirTextField(label: 'البريد', pill: true)),
      );
      await tester.pumpWidget(
        _app(
          const OnAirTextField(
            label: 'البريد',
            pill: true,
            errorText: 'الحقل ده مطلوب.',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_field(tester).label, 'البريد');
      expect(
        _nodes(tester).where((node) => node.flagsCollection.isLiveRegion),
        hasLength(1),
      );
      expect(tester.takeAnnouncements(), isEmpty);
      handle.dispose();
    });

    testWidgets('where announcements work the error is announced', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const OnAirTextField(label: 'البريد'), supportsAnnounce: true),
      );
      await tester.pumpWidget(
        _app(
          const OnAirTextField(label: 'البريد', errorText: 'مطلوب'),
          supportsAnnounce: true,
        ),
      );

      expect(tester.takeAnnouncements().map((a) => a.message), ['مطلوب']);
    });
  });

  testWidgets('a question is one node that says it is open (A11Y-31)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(const FaqTile(question: 'إزاي أحجز؟', answer: 'من صفحة الشقة')),
    );
    var nodes = _nodes(tester);
    expect(nodes.map((node) => node.label), ['إزاي أحجز؟']);
    expect(nodes.single.flagsCollection.isExpanded, Tristate.isFalse);

    await tester.tap(find.text('إزاي أحجز؟'));
    await tester.pumpAndSettle();
    nodes = _nodes(tester);
    expect(nodes.map((node) => node.label), ['إزاي أحجز؟', 'من صفحة الشقة']);
    expect(nodes.first.flagsCollection.isExpanded, Tristate.isTrue);
    handle.dispose();
  });

  for (final style in RangeCalendarStyle.values) {
    testWidgets('the nights of a stay are chosen, ${style.name} (A11Y-25)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: RangeCalendar(
              today: DateOnly(2026, 12, 1),
              initialMonth: DateOnly(2026, 12, 1),
              selectedCheckIn: DateOnly(2026, 12, 8),
              selectedCheckOut: DateOnly(2026, 12, 11),
              onDayTap: (_) {},
              style: style,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final chosen = _nodes(tester)
          .where((node) => node.flagsCollection.isSelected == Tristate.isTrue)
          .map((node) => node.label.split('،').first);
      expect(chosen, ['8 ديسمبر', '9 ديسمبر', '10 ديسمبر', '11 ديسمبر']);
      handle.dispose();
    });
  }

  testWidgets('the counter says the words on screen, once (A11Y-34)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        CounterStepper(
          value: 1,
          min: 1,
          max: 5,
          onChanged: (_) {},
          label: 'عدد الضيوف',
          spokenValue: 'أي عدد',
          decrementTooltip: 'قلّل',
          incrementTooltip: 'زوّد',
        ),
      ),
    );
    final counter = _nodes(tester).first;
    expect(counter.value, 'أي عدد');
    expect(counter.label, 'عدد الضيوف');
    handle.dispose();
  });

  testWidgets('the end of a resend wait is announced (A11Y-35)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    Widget resend({required bool ready}) => _app(
      TextButton(
        onPressed: ready ? () {} : null,
        child: AnnounceWhenReady(
          ready: ready,
          child: Text(ready ? 'إعادة الإرسال' : 'استنى'),
        ),
      ),
    );
    bool live() => _nodes(tester).single.flagsCollection.isLiveRegion;

    await tester.pumpWidget(resend(ready: false));
    expect(live(), isFalse);
    await tester.pumpWidget(resend(ready: true));
    await tester.pumpAndSettle();
    expect(live(), isTrue);

    // Ready from the start: nothing ended.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(resend(ready: true));
    expect(live(), isFalse);
    handle.dispose();
  });

  testWidgets('a confirmation says its question when it opens (A11Y-36)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => unawaited(
              OnAirConfirmDialog.ask(
                context,
                title: 'متأكد؟',
                body: 'هيرجعلك EGP 0.00.',
                confirmLabel: 'أيوه',
                cancelLabel: 'رجوع',
              ),
            ),
            child: const Text('افتح'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('متأكد؟\nهيرجعلك EGP 0.00.'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a new staff reply is announced (A11Y-37)', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        MessageBubble(
          author: MessageAuthor.onAir,
          body: 'تمام',
          time: DateTime.utc(2026, 12, 1, 10),
          announce: true,
        ),
      ),
    );

    expect(
      _nodes(tester).where((node) => node.flagsCollection.isLiveRegion),
      hasLength(1),
    );
    handle.dispose();
  });

  testWidgets('a notice is read where it stands (A11Y-40)', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        ListView(
          children: const [
            // The shape of the cancellation and damage claim pages.
            Center(
              child: Column(
                children: [
                  Card(child: Text('المبلغ')),
                  NoticeCard(icon: Icons.info_outline, message: 'الشرح'),
                  InfoBanner(message: 'التنبيه', tone: StatusTone.info),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    expect(_nodes(tester).map((node) => node.label), [
      'المبلغ',
      'الشرح',
      'التنبيه',
    ]);
    handle.dispose();
  });

  test('the fixed color pairs reach 4.5:1 (A11Y-08, 09, 11)', () {
    double contrast(Color a, Color b) {
      final high = math.max(a.computeLuminance(), b.computeLuminance());
      final low = math.min(a.computeLuminance(), b.computeLuminance());
      return (high + 0.05) / (low + 0.05);
    }

    for (final theme in [OnAirTheme.light, OnAirTheme.dark]) {
      final colors = theme.extension<OnAirColors>()!;
      final pairs = {
        'warning': (colors['onWarningContainer'], colors['warningContainer']),
        'warning banner': (colors.textPrimary, colors['warningContainer']),
        'weekday names': (colors['textMuted'], colors.surface),
        if (theme.brightness == Brightness.dark) ...{
          'text button on surface': (colors['textAccent'], colors.surface),
          'text button on page': (colors['textAccent'], colors.background),
        },
      };
      for (final MapEntry(:key, :value) in pairs.entries) {
        expect(
          contrast(value.$1, value.$2),
          greaterThanOrEqualTo(4.5),
          reason: '$key, ${theme.brightness.name}',
        );
      }
    }
    expect(
      OnAirTheme.dark.textButtonTheme.style?.foregroundColor?.resolve({}),
      OnAirColors.dark['textAccent'],
    );
  });

  test('counts and short times are said as words (A11Y-32, 38, 49)', () {
    expect(ar.unreadBadge(1), 'إشعار واحد غير مقروء');
    expect(ar.unreadBadge(2), 'إشعاران غير مقروءين');
    expect(ar.unreadBadge(4), '4 إشعارات غير مقروءة');
    expect(ar.unreadBadge(11), '11 إشعارًا غير مقروء');
    expect(ar.ratingSemantics('4.5', 2), 'التقييم 4.5 من 5، تقييمين');

    final now = DateTime.utc(2026, 12, 1, 12);
    expect(
      relativeTimeSpoken(now.subtract(const Duration(minutes: 4)), now, ar),
      'من 4 دقايق',
    );
    expect(
      relativeTimeSpoken(now.subtract(const Duration(hours: 2)), now, ar),
      'من ساعتين',
    );
  });
}
