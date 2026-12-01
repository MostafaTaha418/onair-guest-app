import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/core/time/stay_range.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/booking/domain/booking_flow_repository.dart';
import 'package:on_air/features/booking/presentation/payment_attempt_cubit.dart';
import 'package:on_air/features/notifications/domain/app_notification.dart';
import 'package:on_air/features/notifications/domain/notifications_repository.dart';

import '../helpers/fake_bookings_repository.dart';
import '../helpers/fake_in_app_browser.dart';
import 'test_app_harness.dart';

final class _CountingNotifications implements NotificationsRepository {
  int unreadCountCalls = 0;

  @override
  Future<int> unreadCount() async {
    unreadCountCalls += 1;
    return 0;
  }

  @override
  Future<List<AppNotification>> list({
    DateTime? before,
    int limit = 30,
  }) async => const [];

  @override
  Future<void> markRead(List<String>? ids) async {}
}

/// The unread count and the unfinished-payment banner belong to a signed-in
/// guest. Asked without a session, the server refuses them (401).
void main() {
  late FakeBookingsRepository bookings;
  late _CountingNotifications notifications;

  setUpAll(() async {
    await initializeDateFormatting('ar');
    CairoTime.initialize();
  });

  setUp(() {
    bookings = FakeBookingsRepository();
    notifications = _CountingNotifications();
  });

  Future<void> resumeApp(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  void forgetCalls() {
    bookings.requestedTabs.clear();
    notifications.unreadCountCalls = 0;
  }

  void expectNoCalls() {
    expect(bookings.requestedTabs, isEmpty);
    expect(notifications.unreadCountCalls, 0);
  }

  testWidgets('a visitor asks for neither at start or on resume', (
    tester,
  ) async {
    await pumpVisitorApp(
      tester,
      bookingsRepository: bookings,
      notificationsRepository: notifications,
    );
    expectNoCalls();

    await resumeApp(tester);

    expectNoCalls();
  });

  testWidgets('a signed-in guest gets both at start and on resume', (
    tester,
  ) async {
    await pumpSignedInApp(
      tester,
      bookingsRepository: bookings,
      notificationsRepository: notifications,
    );
    expect(bookings.requestedTabs, isNotEmpty);
    expect(notifications.unreadCountCalls, isPositive);
    forgetCalls();

    await resumeApp(tester);

    expect(bookings.requestedTabs, isNotEmpty);
    expect(notifications.unreadCountCalls, isPositive);
  });

  testWidgets('a session that ends with an open payment asks for neither', (
    tester,
  ) async {
    await pumpSignedInApp(
      tester,
      inAppBrowser: FakeInAppBrowser(),
      bookingsRepository: bookings,
      notificationsRepository: notifications,
    );
    final context = tester.element(find.byType(Navigator).first);
    final payment = context.read<PaymentAttemptCubit>();
    final quote = await context.read<BookingFlowRepository>().quote(
      propertyId: '00000000-0000-4000-8000-00000000001f',
      stay: StayRange(
        CairoTime.today().addDays(20),
        CairoTime.today().addDays(23),
      ),
      guests: 2,
      termsHash: 'mock-terms-1',
    );
    await payment.pay(quote);
    expect(payment.state, isA<AttemptOpened>());
    forgetCalls();

    // Ending the session drops the attempt, which used to refresh the banner.
    context.read<AuthCubit>().sessionEnded('/');
    await tester.pumpAndSettle();
    expect(payment.state, isA<AttemptIdle>());
    expectNoCalls();

    await resumeApp(tester);

    expectNoCalls();
  });
}
