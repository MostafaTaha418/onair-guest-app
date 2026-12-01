import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/design_system/components/state_views.dart';

import '../helpers/fake_connectivity.dart';
import 'test_app_harness.dart';

final class _Connectivity extends Mock implements Connectivity {}

void main() {
  testWidgets(
    'offline banner appears and disables server action until online',
    (tester) async {
      final updates = StreamController<List<ConnectivityResult>>.broadcast();
      addTearDown(updates.close);
      final connectivity = _Connectivity();
      when(
        () => connectivity.onConnectivityChanged,
      ).thenAnswer((_) => updates.stream);
      when(
        connectivity.checkConnectivity,
      ).thenAnswer((_) async => [ConnectivityResult.wifi]);
      final cubit = ConnectivityCubit(connectivity: connectivity);
      addTearDown(cubit.close);
      await pumpVisitorApp(tester, connectivityCubit: cubit);
      expect(find.byType(OfflineBanner), findsNothing);

      updates.add([ConnectivityResult.none]);
      await tester.pumpAndSettle();
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byKey(const ValueKey('nav-notifications')), findsOneWidget);

      updates.add([ConnectivityResult.wifi]);
      await tester.pumpAndSettle();
      expect(find.byType(OfflineBanner), findsNothing);
      expect(find.byKey(const ValueKey('nav-notifications')), findsOneWidget);
    },
  );

  testWidgets('the offline banner never covers a screen header', (
    tester,
  ) async {
    final connectivity = FakeConnectivity();
    addTearDown(connectivity.dispose);
    await pumpSignedInApp(
      tester,
      connectivityCubit: connectivity.createCubit(),
    );
    // A phone with a status bar: the banner takes its inset once.
    tester.view
      ..physicalSize = const Size(1200, 2400)
      ..padding = const FakeViewPadding(top: 72);
    addTearDown(tester.view.reset);
    final context = tester.element(find.byType(Scaffold).first);
    GoRouter.of(context).go(
      AppRoutes.remainingPayment('b0000000-0000-4000-8000-000000000004'),
    );
    await tester.pumpAndSettle();
    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(Text),
    );
    final online = tester.getRect(title.first);
    final onlineHeader = tester.getRect(find.byType(AppBar));

    connectivity.goOffline();
    await tester.pumpAndSettle();
    final banner = tester.getRect(find.byType(OfflineBanner).first);

    expect(
      tester.getRect(title.first).top,
      greaterThanOrEqualTo(banner.bottom),
    );
    // The header sits under the banner and drops the status bar inset the
    // banner now holds.
    expect(
      tester.getRect(find.byType(AppBar)).height,
      lessThan(onlineHeader.height),
    );

    connectivity.goOnline();
    await tester.pumpAndSettle();
    expect(tester.getRect(title.first), online);
  });
}
