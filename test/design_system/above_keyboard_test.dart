import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/design_system/components/above_keyboard.dart';
import 'package:on_air/design_system/components/bottom_action_bar.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required double keyboard}) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: OnAirTheme.light,
        home: Scaffold(
          body: const SingleChildScrollView(child: TextField()),
          bottomNavigationBar: BottomActionBar(
            leading: const SizedBox.shrink(),
            action: FilledButton(onPressed: () {}, child: const Text('send')),
          ),
        ),
      ),
    );
  }

  testWidgets('the bottom bar rises above the keyboard', (tester) async {
    await pump(tester, keyboard: 320);

    expect(
      tester.getRect(find.byType(FilledButton)).bottom,
      lessThanOrEqualTo(480),
    );
  });

  testWidgets('opening the keyboard keeps the field and its focus', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: OnAirTheme.light,
        home: const Scaffold(
          bottomNavigationBar: AboveKeyboard(
            child: Material(child: TextField()),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final field = tester.state<EditableTextState>(find.byType(EditableText));

    // A rebuilt field would lose focus and close the keyboard it just opened.
    for (final keyboard in [320.0, 0.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pump();

      expect(
        tester.state<EditableTextState>(find.byType(EditableText)),
        same(field),
      );
      expect(field.widget.focusNode.hasFocus, isTrue);
    }
  });

  testWidgets('without a keyboard it sits at the bottom', (tester) async {
    await pump(tester, keyboard: 0);

    expect(tester.getRect(find.byType(BottomActionBar)).bottom, 800);
  });
}
