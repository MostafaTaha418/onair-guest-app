import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/app.dart';
import 'package:on_air/app/router/incoming_links.dart';
import 'package:on_air/core/cache/json_file_cache.dart';
import 'package:on_air/core/config/app_config.dart';
import 'package:on_air/core/config/app_config_repository.dart';
import 'package:on_air/core/config/version_gate.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/files/attachment_picker.dart';
import 'package:on_air/core/files/image_sanitizer.dart';
import 'package:on_air/core/files/private_file_uploader.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/payments/in_app_browser.dart';
import 'package:on_air/core/push/notification_permission.dart';
import 'package:on_air/core/push/push_messages.dart';
import 'package:on_air/core/realtime/notification_signal.dart';
import 'package:on_air/core/share/share_service.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/auth_repository.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/bookings/domain/bookings_repository.dart';
import 'package:on_air/features/home/data/home_feed_cache.dart';
import 'package:on_air/features/listings/data/reference_data_cache.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';
import 'package:on_air/features/notifications/domain/notifications_repository.dart';
import 'package:on_air/features/notifications/presentation/push_permission_coordinator.dart';
import 'package:on_air/features/search/domain/last_search_store.dart';
import 'package:on_air/features/support/domain/support_case.dart';
import 'package:on_air/features/support/domain/support_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/controllable_push_message_source.dart';
import '../helpers/fake_app_config_repository.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_booking_backend.dart';
import '../helpers/fake_listings_repository.dart';
import '../helpers/fake_share_service.dart';
import '../helpers/fake_support_files.dart';
import '../helpers/fake_support_repository.dart';

Future<void> pumpVisitorApp(
  WidgetTester tester, {
  ConnectivityCubit? connectivityCubit,
  VersionGate? versionGate,
  ListingsRepository? listingsRepository,
  InAppBrowser? inAppBrowser,
  BookingsRepository? bookingsRepository,
  NotificationsRepository? notificationsRepository,
}) async {
  await _pumpApp(
    tester,
    connectivityCubit: connectivityCubit,
    versionGate: versionGate,
    listingsRepository: listingsRepository,
    inAppBrowser: inAppBrowser,
    bookingsRepository: bookingsRepository,
    notificationsRepository: notificationsRepository,
  );
}

Future<void> pumpSignedInApp(
  WidgetTester tester, {
  ConnectivityCubit? connectivityCubit,
  ListingsRepository? listingsRepository,
  InAppBrowser? inAppBrowser,
  BookingsRepository? bookingsRepository,
  NotificationsRepository? notificationsRepository,
}) async {
  await _pumpApp(
    tester,
    connectivityCubit: connectivityCubit,
    account: GuestAccount(
      status: AccountStatus.active,
      id: 'guest',
      phone: '+201012345678',
      phoneVerified: true,
      fullName: 'Guest',
      acceptedTermsVersion: 'v1',
      acceptedTermsAt: DateTime.utc(2026),
    ),
    listingsRepository: listingsRepository,
    inAppBrowser: inAppBrowser,
    bookingsRepository: bookingsRepository,
    notificationsRepository: notificationsRepository,
  );
}

Future<void> pumpVisitorAppWithLinks(
  WidgetTester tester, {
  required UriLinkSource uriLinkSource,
  required String linkDomain,
  ListingsRepository? listingsRepository,
  Duration? restoreDelay,
}) async {
  await _pumpApp(
    tester,
    uriLinkSource: uriLinkSource,
    linkDomain: linkDomain,
    listingsRepository: listingsRepository,
    restoreDelay: restoreDelay,
  );
}

Future<void> _pumpApp(
  WidgetTester tester, {
  ConnectivityCubit? connectivityCubit,
  GuestAccount? account,
  UriLinkSource? uriLinkSource,
  String? linkDomain,
  VersionGate? versionGate,
  ListingsRepository? listingsRepository,
  InAppBrowser? inAppBrowser,
  Duration? restoreDelay,
  BookingsRepository? bookingsRepository,
  NotificationsRepository? notificationsRepository,
}) async {
  final auth = FakeAuthRepository()..account = account;
  if (restoreDelay != null) {
    auth.restoreBarrier = Future<void>.delayed(restoreDelay);
  }
  addTearDown(auth.dispose);
  final bookingBackend = FakeBookingBackend();
  addTearDown(bookingBackend.dispose);
  final support = FakeSupportRepository()
    ..pages.add(const CasePage(items: [], nextCursor: null));
  addTearDown(support.changes.close);
  addTearDown(support.connected.close);
  final config = FakeAppConfigRepository(
    const AppConfig(
      minSupportedBuildAndroid: 1,
      minSupportedBuildIos: 1,
      supportPhone: '+201000000000',
      currentTermsVersion: 'v1',
    ),
  );
  SharedPreferences.setMockInitialValues({});
  final pushSource = ControllablePushMessageSource();
  addTearDown(pushSource.dispose);
  final listings = listingsRepository ?? FakeListingsRepository();
  final cacheDirectory = Directory.systemTemp.createTempSync(
    'on_air_test_cache',
  );
  addTearDown(() => cacheDirectory.deleteSync(recursive: true));
  final cache = JsonFileCache(
    directory: cacheDirectory,
    fileName: 'discovery_cache.json',
    schema: 1,
  );
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: auth),
        RepositoryProvider<AppConfigSource>.value(value: config),
        RepositoryProvider<AppLogger>.value(value: AppLogger(sink: (_) {})),
        RepositoryProvider<ListingsRepository>.value(value: listings),
        RepositoryProvider<JsonFileCache>.value(value: cache),
        RepositoryProvider<ReferenceDataCache>.value(
          value: ReferenceDataCache(listings, cache),
        ),
        RepositoryProvider<LastSearchStore>.value(value: LastSearchStore()),
        RepositoryProvider<HomeFeedCache>.value(value: HomeFeedCache(cache)),
        RepositoryProvider<NotificationSignalSource>.value(
          value: ControllableNotificationSignalSource(),
        ),
        RepositoryProvider<ShareService>.value(value: FakeShareService()),
        RepositoryProvider<ShareLinks>.value(
          value: const ShareLinks(linkDomain: 'on-air.website'),
        ),
        ...bookingBackend.appProviders(),
        // The nearest provider wins, so these replace the mock backend's.
        if (bookingsRepository != null)
          RepositoryProvider<BookingsRepository>.value(
            value: bookingsRepository,
          ),
        if (notificationsRepository != null)
          RepositoryProvider<NotificationsRepository>.value(
            value: notificationsRepository,
          ),
        RepositoryProvider<NotificationPermission>.value(
          value: FakeNotificationPermission(),
        ),
        RepositoryProvider<PushMessageSource>.value(value: pushSource),
        RepositoryProvider<PushPermissionCoordinator>.value(
          value: PushPermissionCoordinator(
            permission: FakeNotificationPermission(),
            devices: null,
          ),
        ),
        RepositoryProvider<SupportRepository>.value(value: support),
        RepositoryProvider<AttachmentPicker>.value(
          value: const EmptyAttachmentPicker(),
        ),
        RepositoryProvider<ImageSanitizer>.value(
          value: fakeSupportSanitizer(),
        ),
        RepositoryProvider<PrivateFileUploader>.value(
          value: fakeSupportUploader,
        ),
      ],
      child: OnAirApp(
        connectivityCubit: connectivityCubit,
        uriLinkSource: uriLinkSource,
        linkDomain: linkDomain,
        versionGate: versionGate,
        inAppBrowser: inAppBrowser,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
