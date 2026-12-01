import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// The vertical list inside [screen]. Horizontal strips (filter chips, the
/// tab pages) are scrollables too, so the axis is what picks it.
Finder verticalListIn(Type screen) => find
    .descendant(
      of: find.byType(screen),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    )
    .first;

/// Registers one list's frame timings (008 T048): [openList] boots the app on
/// mock data and returns the list's [Scrollable], which is then flung down and
/// back up while every frame is timed. The summary reaches
/// test_driver/perf_driver.dart as `<name>_scroll`.
///
/// A remote run would measure the network instead of the list, so it skips
/// with a printed reason.
void scrollPerfTest(
  String name, {
  required Future<Finder> Function(WidgetTester tester) openList,
  int flings = 10,
}) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const remote = String.fromEnvironment('BACKEND_MODE') == 'remote';

  testWidgets(
    'flinging the $name list reports its frame times (${name}_scroll)',
    // A guest without a screen reader: tests build the semantics tree by
    // default, which would be timed too.
    semanticsEnabled: false,
    (tester) async {
      if (remote) {
        // The skip reason must reach the console on a device run.
        // ignore: avoid_print
        print(
          'Skipping the $name scroll-perf run: it measures the mock fixture '
          'list (BACKEND_MODE=remote would measure the network instead).',
        );
        return;
      }

      final list = await openList(tester);

      // Every frame the app asks for is drawn, as when a guest scrolls. The
      // default policy draws only pumped frames, so the list would jump.
      final policy = binding.framePolicy;
      binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
      addTearDown(() => binding.framePolicy = policy);

      var deepest = 0.0;
      // Frame timings rather than `traceAction`: the timeline's ring buffer
      // keeps only the last couple of seconds of a scroll this long.
      await binding.watchPerformance(() async {
        for (final direction in const [-1.0, 1.0]) {
          for (var fling = 0; fling < flings; fling++) {
            await tester.fling(list, Offset(0, direction * 800), 3000);
            await tester.pumpAndSettle();
          }
          if (direction < 0) {
            deepest = tester.state<ScrollableState>(list).position.pixels;
          }
        }
      }, reportKey: '${name}_scroll');

      // A list that did not move would report flattering, empty timings.
      expect(deepest, greaterThan(2000));
    },
  );
}
