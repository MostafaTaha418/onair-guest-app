import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/settings/app_settings_cubit.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/core/cache/json_file_cache.dart';
import 'package:on_air/core/config/mock_backend.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/realtime/notification_signal.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/core/time/date_only.dart';
import 'package:on_air/core/time/stay_range.dart';
import 'package:on_air/features/account/data/mock_account_server.dart';
import 'package:on_air/features/account/presentation/delete/delete_account_cubit.dart';
import 'package:on_air/features/account/presentation/notifications/preferences_cubit.dart';
import 'package:on_air/features/account/presentation/security/change_password_cubit.dart';
import 'package:on_air/features/account/presentation/security/security_cubit.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/auth/phone_verification/data/mock_phone_verification_repository.dart';
import 'package:on_air/features/auth/phone_verification/domain/phone_verification_repository.dart';
import 'package:on_air/features/auth/phone_verification/presentation/phone_verification_cubit.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/booking/presentation/booking_flow_cubit.dart';
import 'package:on_air/features/booking/presentation/payment_attempt_cubit.dart';
import 'package:on_air/features/booking/presentation/payment_verification_cubit.dart';
import 'package:on_air/features/booking/presentation/verify_identity_cubit.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/domain/booking_status.dart';
import 'package:on_air/features/bookings/presentation/booking_details_cubit.dart';
import 'package:on_air/features/bookings/presentation/bookings_cubit.dart';
import 'package:on_air/features/bookings/presentation/unfinished_payment_cubit.dart';
import 'package:on_air/features/favorites/data/memory_favorites_repository.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/home/data/home_feed_cache.dart';
import 'package:on_air/features/home/presentation/home_cubit.dart';
import 'package:on_air/features/listings/data/reference_data_cache.dart';
import 'package:on_air/features/notifications/presentation/notifications_cubit.dart';
import 'package:on_air/features/notifications/presentation/unread_count_cubit.dart';
import 'package:on_air/features/property/presentation/availability_cubit.dart';
import 'package:on_air/features/property/presentation/property_cubit.dart';
import 'package:on_air/features/property/presentation/reviews_cubit.dart';
import 'package:on_air/features/search/domain/last_search_store.dart';
import 'package:on_air/features/search/domain/search_criteria.dart';
import 'package:on_air/features/search/presentation/filters_count_cubit.dart';
import 'package:on_air/features/search/presentation/search_cubit.dart';
import 'package:on_air/features/stay/presentation/cancellation/cancellation_cubit.dart';
import 'package:on_air/features/stay/presentation/cash/cash_confirm_cubit.dart';
import 'package:on_air/features/stay/presentation/cash/cash_receipt_cubit.dart';
import 'package:on_air/features/stay/presentation/claims/damage_claim_cubit.dart';
import 'package:on_air/features/stay/presentation/offer/replacement_offer_cubit.dart';
import 'package:on_air/features/stay/presentation/remaining_payment/remaining_payment_cubit.dart';
import 'package:on_air/features/stay/presentation/stay_ack/stay_ack_cubit.dart';
import 'package:on_air/features/support/data/faq_cache.dart';
import 'package:on_air/features/support/data/mock_support_server.dart';
import 'package:on_air/features/support/presentation/faq/faq_cubit.dart';
import 'package:on_air/features/support/presentation/home/support_home_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_booking_backend.dart';
import '../helpers/fake_connectivity.dart';

/// 008 T054 (FR-024): leaving a screen while its request is still on the way.
/// Each cubit starts the request, closes, and must ignore the late answer; a
/// subscription it opened must be gone. Cubits whose own test file already
/// covers this (payment verification polling, location suggestions, reviews
/// being sent) are not repeated here; the support composers are in their own
/// files.
void main() {
  const propertyId = '00000000-0000-4000-8000-00000000001f';
  String booking(String tail) => 'b0000000-0000-4000-8000-0000000000$tail';

  late FakeBookingBackend backend;
  late FakeConnectivity network;
  late ConnectivityCubit connectivity;
  late _Signals signals;
  late MockAuthRepository auth;
  late MockAccountServer account;
  late MockSupportServer support;
  late Directory directory;
  final logger = AppLogger(sink: (_) {});

  setUpAll(CairoTime.initialize);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    backend = FakeBookingBackend(includeG3Fixtures: true);
    network = FakeConnectivity();
    connectivity = network.createCubit();
    signals = _Signals();
    auth = MockAuthRepository();
    await auth.signInEmail(
      'legacy@onair.test',
      MockAuthRepository.legacyPassword,
    );
    account = MockAccountServer(auth: auth, latency: Duration.zero);
    support = MockSupportServer(latency: Duration.zero);
    directory = Directory.systemTemp.createTempSync('on_air_close');
  });
  tearDown(() async {
    await connectivity.close();
    network.dispose();
    await signals.controller.close();
    await auth.dispose();
    backend.dispose();
    directory.deleteSync(recursive: true);
  });

  /// Starts [request], closes [cubit] before the answer, and expects the
  /// answer to change nothing: emitting after close throws.
  Future<void> leaveDuring<S>(
    Cubit<S> cubit,
    Future<Object?> Function() request,
  ) async {
    final pending = request();
    final closing = cubit.close();
    await expectLater(pending, completes);
    await closing;
    // Work the request left behind runs before the test ends.
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  /// The waits of a second or more that [action] starts, so a test can see
  /// that closing cancels them.
  Future<List<Timer>> timersStartedBy(Future<void> Function() action) async {
    final timers = <Timer>[];
    await runZoned(
      action,
      zoneSpecification: ZoneSpecification(
        createTimer: (self, parent, zone, duration, callback) {
          final timer = parent.createTimer(zone, duration, callback);
          if (duration >= const Duration(seconds: 1)) timers.add(timer);
          return timer;
        },
        createPeriodicTimer: (self, parent, zone, period, callback) {
          final timer = parent.createPeriodicTimer(zone, period, callback);
          timers.add(timer);
          return timer;
        },
      ),
    );
    return timers;
  }

  JsonFileCache fileCache(String name) =>
      JsonFileCache(directory: directory, fileName: name, schema: 1);

  group('app settings and account', () {
    test('settings', () async {
      final cubit = AppSettingsCubit(
        store: const AppSettingsStore(),
        loadEnglishEnabled: () async => true,
      );
      await leaveDuring(cubit, () => cubit.setThemeMode(ThemeMode.dark));
    });

    test('connectivity cancels its subscription', () async {
      final own = FakeConnectivity();
      final cubit = own.createCubit();
      expect(own.controller.hasListener, isTrue);
      await cubit.close();
      expect(own.controller.hasListener, isFalse);
      own.dispose();
    });

    test('auth', () async {
      final cubit = AuthCubit(auth);
      await leaveDuring(cubit, cubit.restore);
    });

    test('delete account', () async {
      final signedIn = AuthCubit(auth);
      await signedIn.restore();
      final cubit = DeleteAccountCubit(repository: account, auth: signedIn);
      await leaveDuring(cubit, cubit.start);
      await signedIn.close();
    });

    test('notification preferences, loading', () async {
      final cubit = PreferencesCubit(
        account,
        deviceNotificationsBlocked: () async => false,
      );
      await leaveDuring(cubit, cubit.load);
    });

    test('notification preferences, saving', () async {
      final cubit = PreferencesCubit(
        account,
        deviceNotificationsBlocked: () async => false,
      );
      await cubit.load();
      final open = (cubit.state as PreferencesReady).preferences.firstWhere(
        (preference) => !preference.isMandatory,
      );
      final channel = open.channels.keys.first;
      await leaveDuring(
        cubit,
        () => cubit.toggle(open.key, channel, !open.enabled(channel)),
      );
    });

    test('change password', () async {
      final cubit = ChangePasswordCubit(account)
        ..setCurrent(MockAuthRepository.legacyPassword)
        ..setNext('Another1!pass')
        ..setConfirm('Another1!pass');
      await leaveDuring(cubit, cubit.submit);
    });

    test('sessions', () async {
      final cubit = SecurityCubit(account);
      await leaveDuring(cubit, cubit.load);
    });

    test('phone verification', () async {
      final cubit = PhoneVerificationCubit(
        MockPhoneVerificationRepository(
          auth: auth,
          deviceIdentity: const MemoryDeviceIdentity(),
        ),
        purpose: PhoneVerificationPurpose.change,
        needsName: false,
        needsTerms: false,
        locale: 'ar',
        currentTermsVersion: 'v1',
      )..onPhoneChanged('01001234567');
      await leaveDuring(cubit, cubit.submit);
    });

    test('phone verification cancels the delivery poll', () async {
      final cubit = PhoneVerificationCubit(
        MockPhoneVerificationRepository(
          auth: auth,
          deviceIdentity: const MemoryDeviceIdentity(),
        ),
        purpose: PhoneVerificationPurpose.change,
        needsName: false,
        needsTerms: false,
        locale: 'ar',
        currentTermsVersion: 'v1',
      )..onPhoneChanged('01001234567');
      final timers = await timersStartedBy(cubit.submit);
      expect(cubit.state, isA<PvCode>());
      expect(timers.where((timer) => timer.isActive), isNotEmpty);
      await cubit.close();
      expect(timers.where((timer) => timer.isActive), isEmpty);
    });
  });

  group('discovery', () {
    test('home cancels its subscriptions and day timer', () async {
      final signedIn = AuthCubit(auth);
      final cubit = HomeCubit(
        repo: backend.listings,
        cache: HomeFeedCache(fileCache('home.json')),
        reference: ReferenceDataCache(
          backend.listings,
          fileCache('reference.json'),
        ),
        connectivity: connectivity,
        auth: signedIn,
      );
      final timers = await timersStartedBy(
        () => leaveDuring(cubit, cubit.start),
      );
      expect(timers, isNotEmpty);
      expect(timers.where((timer) => timer.isActive), isEmpty);
      // A later change of either source reaches nothing.
      await signedIn.restore();
      network
        ..goOffline()
        ..goOnline();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await signedIn.close();
    });

    test('search', () async {
      final cubit = SearchCubit(
        repo: backend.listings,
        lastSearch: LastSearchStore(),
        connectivity: connectivity,
      );
      await leaveDuring(cubit, () => cubit.search(SearchCriteria.empty));
    });

    test('filter count cancels its debounce', () async {
      final cubit = FiltersCountCubit(
        repo: backend.listings,
        debounce: const Duration(minutes: 1),
      );
      final timers = await timersStartedBy(
        () async => cubit.recount(SearchCriteria.empty),
      );
      expect(timers.single.isActive, isTrue);
      await cubit.close();
      expect(timers.single.isActive, isFalse);
    });

    test('property', () async {
      final cubit = PropertyCubit(
        repo: backend.listings,
        connectivity: connectivity,
        propertyId: propertyId,
      );
      await leaveDuring(cubit, cubit.load);
    });

    test('availability', () async {
      final cubit = AvailabilityCubit(
        repo: backend.listings,
        propertyId: propertyId,
        onStayConfirmed: (_) {},
      );
      await leaveDuring(
        cubit,
        () => cubit.showMonth(DateOnly(2026, 11, 1)),
      );
    });

    test('reviews', () async {
      final cubit = ReviewsCubit(
        repo: backend.listings,
        propertyId: propertyId,
      );
      await leaveDuring(cubit, cubit.load);
    });

    test('favorites cancels its sign-in subscription', () async {
      final signedIn = AuthCubit(auth);
      final cubit = FavoritesCubit(
        repository: MemoryFavoritesRepository(),
        listings: backend.listings,
        auth: signedIn,
      );
      await cubit.close();
      await signedIn.restore();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await signedIn.close();
    });
  });

  group('booking and payment', () {
    test('booking flow', () async {
      final property = await backend.listings.property(propertyId);
      final cubit = BookingFlowCubit(
        listings: backend.listings,
        flow: backend.server,
        connectivity: connectivity,
        propertyId: propertyId,
        termsHash: property.termsVersion,
      );
      await leaveDuring(cubit, cubit.load);
    });

    test('booking flow cancels the quote’s expiry timer', () async {
      final property = await backend.listings.property(propertyId);
      backend.server.quoteTtl = const Duration(minutes: 5);
      final cubit = BookingFlowCubit(
        listings: backend.listings,
        flow: backend.server,
        connectivity: connectivity,
        propertyId: propertyId,
        termsHash: property.termsVersion,
        initialStay: StayRange.tryCreate(
          DateOnly(2026, 11, 20),
          DateOnly(2026, 11, 23),
          DateOnly(2026, 11, 1),
        ),
        today: () => DateOnly(2026, 11, 1),
        now: () => DateTime.utc(2026, 11, 1, 10),
      );
      await cubit.load();
      final timers = await timersStartedBy(cubit.requestQuote);
      expect(timers.where((timer) => timer.isActive), hasLength(1));
      await cubit.close();
      expect(timers.where((timer) => timer.isActive), isEmpty);
    });

    test('starting a payment', () async {
      final property = await backend.listings.property(propertyId);
      final quote = await backend.server.quote(
        propertyId: propertyId,
        stay: StayRange.tryCreate(
          DateOnly(2026, 11, 20),
          DateOnly(2026, 11, 23),
          DateOnly(2026, 11, 1),
        )!,
        guests: 1,
        termsHash: property.termsVersion,
      );
      final cubit = PaymentAttemptCubit(
        flow: backend.server,
        store: backend.paymentAttempts,
        browser: () => throw StateError('a closed attempt opens nothing'),
        logger: logger,
      );
      await leaveDuring(cubit, () => cubit.pay(quote));
    });

    test('identity check', () async {
      final cubit = VerifyIdentityCubit(flow: backend.server, auth: auth);
      await leaveDuring(cubit, cubit.start);
    });

    test('payment verification drops its signal subscription', () async {
      final cubit = PaymentVerificationCubit(
        bookings: backend.server,
        signals: signals,
        bookingId: booking('03'),
        logger: logger,
      )..start();
      expect(signals.controller.hasListener, isTrue);
      await cubit.close();
      expect(signals.controller.hasListener, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });

    test('booking details drops its signal subscription', () async {
      final cubit = BookingDetailsCubit(
        bookings: backend.server,
        cache: backend.cache,
        arrival: backend.arrivalInstructions,
        signals: signals,
        connectivity: connectivity,
        bookingId: booking('01'),
      );
      expect(signals.controller.hasListener, isTrue);
      await leaveDuring(cubit, cubit.load);
      expect(signals.controller.hasListener, isFalse);
    });

    test('my bookings', () async {
      final cubit = BookingsCubit(
        bookings: backend.server,
        cache: backend.cache,
        connectivity: connectivity,
      );
      await leaveDuring(cubit, () => cubit.start(BookingTab.current));
    });

    test('unfinished payment', () async {
      final cubit = UnfinishedPaymentCubit(
        bookings: backend.server,
        attempts: backend.paymentAttempts,
      );
      await leaveDuring(cubit, cubit.refresh);
    });

    test('remaining payment', () async {
      final cubit = RemainingPaymentCubit(
        bookings: backend.server,
        registry: BookingActionRegistry.g5(),
        connectivity: connectivity,
        bookingId: booking('20'),
      );
      await leaveDuring(cubit, cubit.load);
    });

    test('remaining payment of a booking that is gone', () async {
      final cubit = RemainingPaymentCubit(
        bookings: backend.server,
        registry: BookingActionRegistry.g5(),
        connectivity: connectivity,
        bookingId: booking('99'),
      );
      await leaveDuring(cubit, cubit.load);
    });
  });

  group('notifications', () {
    test('unread count drops its signal subscription', () async {
      final cubit = UnreadCountCubit(
        notifications: backend.server,
        signals: signals,
      );
      expect(signals.controller.hasListener, isTrue);
      await leaveDuring(cubit, cubit.refresh);
      expect(signals.controller.hasListener, isFalse);
    });

    test('feed drops its signal subscription', () async {
      final unread = UnreadCountCubit(
        notifications: backend.server,
        signals: _Signals(),
      );
      final cubit = NotificationsCubit(
        notifications: backend.server,
        signals: signals,
        connectivity: connectivity,
        unread: unread,
      );
      expect(signals.controller.hasListener, isTrue);
      await leaveDuring(cubit, cubit.load);
      expect(signals.controller.hasListener, isFalse);
      await unread.close();
    });
  });

  group('stay', () {
    test('cancellation', () async {
      final cubit = CancellationCubit(
        stay: backend.stay,
        attempts: backend.actionAttempts,
        connectivity: connectivity,
        logger: logger,
        bookingId: booking('23'),
      );
      await leaveDuring(cubit, cubit.load);
    });

    test('cash confirmation', () async {
      final cubit = CashConfirmCubit(
        bookings: backend.server,
        stay: backend.stay,
        attempts: backend.actionAttempts,
        registry: BookingActionRegistry.g5(),
        connectivity: connectivity,
        logger: logger,
        bookingId: booking('28'),
      );
      await leaveDuring(cubit, cubit.load);
    });

    test('cash receipt', () async {
      final cubit = CashReceiptCubit(
        bookings: backend.server,
        cache: backend.cache,
        connectivity: connectivity,
        bookingId: booking('01'),
        paymentId: 'missing',
      );
      await leaveDuring(cubit, cubit.load);
    });

    DamageClaimCubit claim(String bookingId) => DamageClaimCubit(
      stay: backend.stay,
      bookings: backend.server,
      attempts: backend.actionAttempts,
      registry: BookingActionRegistry.g5(),
      connectivity: connectivity,
      logger: logger,
      bookingId: bookingId,
      claimId: 'e0000000-0000-4000-8000-000000000001',
    );

    test('damage claim', () async {
      final cubit = claim(booking('25'));
      await leaveDuring(cubit, cubit.load);
    });

    test('damage claim opened under another booking', () async {
      final cubit = claim(booking('01'));
      await leaveDuring(cubit, cubit.load);
    });

    test('replacement offer', () async {
      final cubit = ReplacementOfferCubit(
        stay: backend.stay,
        attempts: backend.actionAttempts,
        logger: logger,
        offerId: 'missing',
      );
      await leaveDuring(cubit, cubit.accept);
    });

    test('check-in confirmation', () async {
      final cubit = StayAckCubit(
        stay: backend.stay,
        logger: logger,
        bookingId: booking('21'),
      );
      await leaveDuring(cubit, cubit.confirmCheckIn);
    });
  });

  group('support', () {
    test('home drops its subscriptions', () async {
      final cubit = SupportHomeCubit(
        repository: support,
        signals: signals,
        connection: connectivity,
      );
      expect(signals.controller.hasListener, isTrue);
      await leaveDuring(cubit, cubit.load);
      expect(signals.controller.hasListener, isFalse);
    });

    test('questions', () async {
      final cubit = FaqCubit(
        repository: support,
        cache: FaqCache(fileCache('faq.json')),
      );
      await leaveDuring(cubit, cubit.load);
    });
  });
}

/// A signal source whose listeners the test can count.
final class _Signals implements NotificationSignalSource {
  final controller = StreamController<NotificationSignal>.broadcast();

  @override
  Stream<NotificationSignal> get signals => controller.stream;

  @override
  Future<void> start(String userId) async {}

  @override
  Future<void> stop() async {}
}
