import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/features/home/presentation/home_screen.dart';
import 'package:on_air/features/property/presentation/property_screen.dart';

import '../test_app_harness.dart';

/// A deep link, a notification or `go` opens a screen with nothing under it.
/// Back must lead to its parent, never close the app or trap the guest.
void main() {
  const property = '550e8400-e29b-41d4-a716-446655440000';
  const booking = '123e4567-e89b-42d3-a456-426614174000';
  const other = '3f2b8c1a-9d4e-4f6a-8b2c-1e5d7a9c0b3f';

  test('every screen outside the tabs has a parent', () {
    const parents = {
      '/property/$property': '/home',
      '/book/$property/dates': '/property/$property',
      '/book/$property/summary': '/property/$property',
      '/book/$property/verify': '/property/$property',
      '/bookings/$booking': '/bookings',
      '/bookings/$booking/remaining-payment': '/bookings/$booking',
      '/bookings/$booking/cash-confirm': '/bookings/$booking',
      '/bookings/$booking/receipts/$other': '/bookings/$booking',
      '/bookings/$booking/cancel': '/bookings/$booking',
      '/bookings/$booking/damage-claim/$other': '/bookings/$booking',
      '/bookings/$booking/review': '/bookings/$booking',
      '/damage-claims/$other': '/bookings',
      '/payment/return': '/bookings',
      '/support': '/account',
      '/support/new': '/support',
      '/support/$other': '/support',
      '/support/faq': '/home',
      '/account/phone': '/account',
      '/account/security': '/account',
      '/account/security/password': '/account/security',
      '/account/notifications': '/account',
      '/account/delete': '/account',
      '/favorites': '/home',
      '/filter-results': '/home',
      '/area-results': '/home',
      '/home/areas': '/home',
      '/home/today': '/home',
      '/home/newest': '/home',
      '/not-available': '/home',
      '/auth/register': '/auth/login',
      '/auth/forgot-password': '/auth/login',
      '/auth/new-password': '/auth/forgot-password',
    };
    for (final entry in parents.entries) {
      expect(AppRoutes.parentOf(entry.key), entry.value, reason: entry.key);
    }
    // The tabs, and the screens that must not be backed out of.
    for (final location in [
      '/home',
      '/search',
      '/bookings',
      '/notifications',
      '/account',
      '/splash',
      '/auth/otp',
      '/auth/complete-profile',
      '/update-required',
      '/account-suspended',
    ]) {
      expect(AppRoutes.parentOf(location), isNull, reason: location);
    }
  });

  GoRouter routerOf(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  // Some of these screens poll, so pumpAndSettle would never return.
  Future<void> settle(WidgetTester tester) async {
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, String location) async {
    routerOf(tester).go(location);
    await settle(tester);
  }

  String path(WidgetTester tester) => routerOf(
    tester,
  ).routerDelegate.currentConfiguration.uri.path;

  Future<bool> systemBack(WidgetTester tester) async {
    final handled = await tester.binding.handlePopRoute();
    await settle(tester);
    return handled;
  }

  // Ends any screen timer before the test does.
  Future<void> leave(WidgetTester tester) => open(tester, AppRoutes.home);

  testWidgets('a property opened by itself goes back to Home', (tester) async {
    await pumpSignedInApp(tester);
    await open(tester, AppRoutes.property(property));
    expect(find.byType(PropertyScreen), findsOneWidget);

    await tester.tap(find.byTooltip('رجوع').first);
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the system back does the same instead of closing the app', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    await open(tester, AppRoutes.property(property));

    expect(await systemBack(tester), isTrue);

    expect(path(tester), AppRoutes.home);
  });

  testWidgets('Android is told the app handles back (predictive back)', (
    tester,
  ) async {
    final handlesBack = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handlesBack.add(call.arguments as bool);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    // The framework only reports once the app has been resumed.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpSignedInApp(tester);

    await open(tester, AppRoutes.property(property));

    expect(handlesBack.last, isTrue);
  });

  testWidgets('booking details shows a back button to the bookings', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    await open(tester, AppRoutes.bookingDetails(booking));

    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    expect(path(tester), AppRoutes.bookings);
  });

  testWidgets('a nested screen walks back one parent at a time', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    await open(tester, AppRoutes.cancelBooking(booking));

    expect(await systemBack(tester), isTrue);
    expect(path(tester), AppRoutes.bookingDetails(booking));
    expect(await systemBack(tester), isTrue);
    expect(path(tester), AppRoutes.bookings);
    await leave(tester);
  });

  testWidgets('the payment return can be left', (tester) async {
    await pumpSignedInApp(tester);
    await open(tester, AppRoutes.paymentReturn(bookingId: booking));

    expect(find.byType(BackButton), findsOneWidget);
    expect(await systemBack(tester), isTrue);
    expect(path(tester), AppRoutes.bookings);
    await leave(tester);
  });

  testWidgets('a support case goes back to support, then to the account', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    await open(tester, AppRoutes.supportCase(other));

    expect(await systemBack(tester), isTrue);
    expect(path(tester), AppRoutes.support);
    expect(await systemBack(tester), isTrue);
    expect(path(tester), AppRoutes.account);
    await leave(tester);
  });

  testWidgets('the booking flow reopened by go goes back to the property', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    await open(tester, '/book/$property/dates?terms=v1');

    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(path(tester), AppRoutes.property(property));
    expect(await systemBack(tester), isTrue);
    expect(path(tester), AppRoutes.home);
  });

  testWidgets('a pushed screen still pops to the screen that pushed it', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    await open(tester, AppRoutes.bookings);
    unawaitedPush(routerOf(tester), AppRoutes.property(property));
    await settle(tester);

    expect(await systemBack(tester), isTrue);

    expect(path(tester), AppRoutes.bookings);
  });
}

void unawaitedPush(GoRouter router, String location) {
  router.push<void>(location).ignore();
}
