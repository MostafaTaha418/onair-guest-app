import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:on_air/app/app.dart';
import 'package:on_air/app/router/incoming_links.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/core/api/generated/export.dart';
import 'package:on_air/core/auth/secure_session_storage.dart';
import 'package:on_air/core/cache/json_file_cache.dart';
import 'package:on_air/core/config/app_config_repository.dart';
import 'package:on_air/core/config/mock_backend.dart';
import 'package:on_air/core/device/app_attestation.dart';
import 'package:on_air/core/device/device_identity.dart';
import 'package:on_air/core/env/env_config.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/core/files/attachment_picker.dart';
import 'package:on_air/core/files/file_url_cache.dart';
import 'package:on_air/core/files/image_sanitizer.dart';
import 'package:on_air/core/files/private_file_store.dart';
import 'package:on_air/core/files/private_file_uploader.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/core/logging/crashlytics_crash_reporter.dart';
import 'package:on_air/core/network/dio_factory.dart';
import 'package:on_air/core/network/request_id_client.dart';
import 'package:on_air/core/network/supabase_token_source.dart';
import 'package:on_air/core/network/user_agent.dart';
import 'package:on_air/core/push/firebase_push_token_source.dart';
import 'package:on_air/core/push/notification_permission.dart';
import 'package:on_air/core/push/push_messages.dart';
import 'package:on_air/core/push/push_token_source.dart';
import 'package:on_air/core/realtime/notification_signal.dart';
import 'package:on_air/core/share/share_service.dart';
import 'package:on_air/core/storage/secure_store.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/features/account/data/mock_account_server.dart';
import 'package:on_air/features/account/data/supabase_account_repository.dart';
import 'package:on_air/features/account/domain/account_repository.dart';
import 'package:on_air/features/account_gate/application/device_registration_service.dart';
import 'package:on_air/features/account_gate/application/personal_data_resetter.dart';
import 'package:on_air/features/account_gate/application/sign_out_service.dart';
import 'package:on_air/features/account_gate/data/device_repository.dart';
import 'package:on_air/features/account_gate/data/mock_device_repository.dart';
import 'package:on_air/features/account_gate/presentation/session_listener.dart';
import 'package:on_air/features/auth/data/mock_auth_repository.dart';
import 'package:on_air/features/auth/data/profile_repository.dart';
import 'package:on_air/features/auth/data/social_credential_source.dart';
import 'package:on_air/features/auth/data/supabase_auth_repository.dart';
import 'package:on_air/features/auth/domain/auth_repository.dart';
import 'package:on_air/features/auth/phone_verification/data/mock_phone_verification_repository.dart';
import 'package:on_air/features/auth/phone_verification/data/supabase_phone_verification_repository.dart';
import 'package:on_air/features/auth/phone_verification/domain/phone_verification_repository.dart';
import 'package:on_air/features/booking/data/payment_attempt_store.dart';
import 'package:on_air/features/booking/data/supabase_booking_flow_repository.dart';
import 'package:on_air/features/booking/domain/booking_flow_repository.dart';
import 'package:on_air/features/bookings/data/arrival_instructions_store.dart';
import 'package:on_air/features/bookings/data/bookings_cache.dart';
import 'package:on_air/features/bookings/data/mock_booking_server.dart';
import 'package:on_air/features/bookings/data/mock_home_feed_with_bookings.dart';
import 'package:on_air/features/bookings/data/supabase_bookings_repository.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/domain/bookings_repository.dart';
import 'package:on_air/features/favorites/data/memory_favorites_repository.dart';
import 'package:on_air/features/favorites/data/supabase_favorites_repository.dart';
import 'package:on_air/features/home/data/home_feed_cache.dart';
import 'package:on_air/features/listings/data/mock_listings_repository.dart';
import 'package:on_air/features/listings/data/reference_data_cache.dart';
import 'package:on_air/features/listings/data/supabase_listings_repository.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';
import 'package:on_air/features/notifications/data/supabase_notifications_repository.dart';
import 'package:on_air/features/notifications/domain/notifications_repository.dart';
import 'package:on_air/features/notifications/presentation/push_permission_coordinator.dart';
import 'package:on_air/features/reviews/data/memory_reviews_write_repository.dart';
import 'package:on_air/features/reviews/data/supabase_reviews_write_repository.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';
import 'package:on_air/features/search/domain/last_search_store.dart';
import 'package:on_air/features/stay/data/action_attempt_store.dart';
import 'package:on_air/features/stay/data/mock_stay_server.dart';
import 'package:on_air/features/stay/data/supabase_stay_repository.dart';
import 'package:on_air/features/stay/domain/stay_repository.dart';
import 'package:on_air/features/support/data/case_live_channel.dart';
import 'package:on_air/features/support/data/faq_cache.dart';
import 'package:on_air/features/support/data/mock_support_server.dart';
import 'package:on_air/features/support/data/supabase_support_repository.dart';
import 'package:on_air/features/support/domain/support_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> bootstrap(String flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  final environment = EnvConfig.fromEnvironment();
  final uriLinkSource = AppLinksUriSource();
  if (environment.flavor != flavor) {
    throw StateError('Entrypoint flavor does not match FLAVOR');
  }
  CairoTime.initialize();
  // Only AppLogger's redacted warnings and errors reach a release log
  // (Guest Plan §11.5).
  if (kReleaseMode) debugPrint = (message, {wrapWidth}) {};
  final logger = AppLogger();
  _routeErrors(logger, const NoopCrashReporter());
  const appSettingsStore = AppSettingsStore();
  if (environment.backendMode == BackendMode.remote) {
    // Native Firebase configuration is supplied by the flavor-specific
    // google-services.json / GoogleService-Info.plist. This reuses Android's
    // auto-created [DEFAULT] app and lets Apple initialize from its plist;
    // supplying generated options here duplicates [DEFAULT] in Android
    // release.
    await Firebase.initializeApp();
  }
  final crashReporter = await startCrashReporting(
    backendMode: environment.backendMode,
    flavor: environment.flavor,
    store: appSettingsStore,
    logger: logger,
  );
  final backend = switch (environment.backendMode) {
    BackendMode.remote => await _remoteBackend(environment),
    BackendMode.mock => _mockBackend(),
  };
  final deviceIdentity = backend.deviceIdentity;
  final favorites = environment.backendMode == BackendMode.remote
      ? SupabaseFavoritesRepository(Supabase.instance.client)
      : MemoryFavoritesRepository();
  final configSource = backend.config;
  final authRepository = backend.auth;
  final pushTokens = backend.pushTokens;
  final devices = backend.devices;
  final deviceRegistrationService = DeviceRegistrationService(
    devices: devices,
    pushTokens: pushTokens,
    platform: defaultTargetPlatform == TargetPlatform.iOS
        ? DevicePlatform.ios
        : DevicePlatform.android,
    locale: () => 'ar',
  );
  final signOutCoordinator = SignOutService(
    devices: devices,
    auth: authRepository,
    pushTokens: pushTokens,
    caches: AppConfigCacheCleaner(configSource),
    preferences: const SharedPreferencesCleaner(),
    // The provider session is cleared too; the device abuse key stays (R13).
    socialSignOut: environment.backendMode == BackendMode.remote
        ? GoogleSignIn.instance.signOut
        : null,
  );
  final sessionEventSource = backend.sessionEvents;
  final discoveryCache = await JsonFileCache.appSupport(
    fileName: 'discovery_cache.json',
    schema: 1,
  );
  final referenceData = ReferenceDataCache(backend.listings, discoveryCache);
  final lastSearchStore = LastSearchStore();
  final homeFeedCache = HomeFeedCache(discoveryCache);
  final bookingsFileCache = await JsonFileCache.appSupport(
    fileName: 'bookings_cache.json',
    schema: 1,
  );
  final paymentAttemptStore = PaymentAttemptStore(backend.secureStore);
  final arrivalInstructions = ArrivalInstructionsStore(backend.secureStore);
  final actionAttempts = ActionAttemptStore(backend.secureStore);
  final bookingsCache = BookingsCache(bookingsFileCache);
  // Public FAQ content: deliberately not in any sign-out cleaner (T059).
  final faqCache = FaqCache(
    await JsonFileCache.appSupport(fileName: 'faq_v1.json', schema: 1),
  );
  final notificationPermission = backend.permission;
  final fileUrls = FileUrlCache(backend.stay);
  final privateFiles = PrivateFileStore(urls: fileUrls);
  final pushPermissionCoordinator = PushPermissionCoordinator(
    permission: notificationPermission,
    devices: deviceRegistrationService,
  );
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<EnvConfig>.value(value: environment),
        RepositoryProvider<AppLogger>.value(value: logger),
        RepositoryProvider<CrashReporter>.value(value: crashReporter),
        // Needed later by the mock OTP server (US5) and the send interceptor.
        RepositoryProvider<DeviceIdentity>.value(value: deviceIdentity),
        RepositoryProvider<PhoneVerificationRepository>.value(
          value: backend.phoneVerification,
        ),
        RepositoryProvider<AppConfigSource>.value(value: configSource),
        RepositoryProvider<AppSettingsStore>.value(value: appSettingsStore),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<PushTokenSource>.value(value: pushTokens),
        RepositoryProvider<DeviceTokenRepository>.value(value: devices),
        RepositoryProvider<ListingsRepository>.value(value: backend.listings),
        RepositoryProvider<JsonFileCache>.value(value: discoveryCache),
        RepositoryProvider<ReferenceDataCache>.value(value: referenceData),
        RepositoryProvider<LastSearchStore>.value(value: lastSearchStore),
        RepositoryProvider<HomeFeedCache>.value(value: homeFeedCache),
        RepositoryProvider<ShareService>.value(
          value: const SharePlusShareService(),
        ),
        RepositoryProvider<ShareLinks>.value(
          value: ShareLinks(linkDomain: environment.linkDomain),
        ),
        RepositoryProvider<BookingsRepository>.value(value: backend.bookings),
        RepositoryProvider<BookingFlowRepository>.value(
          value: backend.bookingFlow,
        ),
        RepositoryProvider<NotificationsRepository>.value(
          value: backend.notifications,
        ),
        RepositoryProvider<NotificationSignalSource>.value(
          value: backend.signals,
        ),
        RepositoryProvider<SecureStore>.value(value: backend.secureStore),
        RepositoryProvider<PaymentAttemptStore>.value(
          value: paymentAttemptStore,
        ),
        RepositoryProvider<ArrivalInstructionsStore>.value(
          value: arrivalInstructions,
        ),
        RepositoryProvider<BookingsCache>.value(value: bookingsCache),
        RepositoryProvider<BookingActionRegistry>.value(
          value: BookingActionRegistry.g5(),
        ),
        RepositoryProvider<MockBookingServer?>.value(
          value: backend.mockServer,
        ),
        RepositoryProvider<StayRepository>.value(value: backend.stay),
        RepositoryProvider<SupportRepository>.value(value: backend.support),
        RepositoryProvider<MockSupportServer?>.value(
          value: backend.mockSupport,
        ),
        RepositoryProvider<AttachmentPicker>.value(
          value: PluginAttachmentPicker(),
        ),
        RepositoryProvider<ImageSanitizer>.value(value: ImageSanitizer()),
        RepositoryProvider<PrivateFileUploader>.value(
          value: backend.uploader.keepingCopiesIn(privateFiles),
        ),
        RepositoryProvider<FileUrlCache>.value(value: fileUrls),
        RepositoryProvider<PrivateFileStore>.value(value: privateFiles),
        RepositoryProvider<FaqCache>.value(value: faqCache),
        RepositoryProvider<AccountRepository>.value(value: backend.account),
        RepositoryProvider<MockAccountServer?>.value(
          value: backend.mockAccount,
        ),
        RepositoryProvider<SignOutCoordinator>.value(
          value: signOutCoordinator,
        ),
        RepositoryProvider<MockStayServer?>.value(value: backend.mockStay),
        RepositoryProvider<ActionAttemptStore>.value(value: actionAttempts),
        RepositoryProvider<NotificationPermission>.value(
          value: notificationPermission,
        ),
        RepositoryProvider<PushMessageSource>.value(value: backend.pushes),
        RepositoryProvider<PushPermissionCoordinator>.value(
          value: pushPermissionCoordinator,
        ),
      ],
      child: OnAirApp(
        appSettingsStore: appSettingsStore,
        syncProfileLocale: (locale) =>
            backend.account.updateProfile(locale: locale),
        heartbeat: backend.account.heartbeat,
        favoritesRepository: favorites,
        reviewsRepository: backend.reviews,
        signOutCoordinator: signOutCoordinator,
        sessionEventSource: sessionEventSource,
        personalDataResetter: personalDataPurge(
          bookingsCache: bookingsCache,
          paymentAttempts: paymentAttemptStore,
          arrivalInstructions: arrivalInstructions,
          actionAttempts: actionAttempts,
          signals: backend.signals,
          fileUrls: fileUrls,
          privateFiles: privateFiles,
        ),
        deviceRegistrationService: deviceRegistrationService,
        uriLinkSource: uriLinkSource,
        linkDomain: environment.linkDomain,
      ),
    ),
  );
}

/// Everything personal the app keeps on the device or in memory. Sign-out and
/// a session the server ended both run it (specs/008 FR-008).
@visibleForTesting
PersonalDataResetter personalDataPurge({
  required BookingsCache bookingsCache,
  required PaymentAttemptStore paymentAttempts,
  required ArrivalInstructionsStore arrivalInstructions,
  required ActionAttemptStore actionAttempts,
  required NotificationSignalSource signals,
  required FileUrlCache fileUrls,
  required PrivateFileStore privateFiles,
}) => CompositePersonalDataResetter([
  bookingsCache.clear,
  paymentAttempts.clear,
  arrivalInstructions.clearAll,
  actionAttempts.clearAll,
  signals.stop,
  // Private signed URLs live in memory only (T099) and the private files in
  // app storage; sign-out drops both with the rest of the personal data.
  () async => fileUrls.clear(),
  privateFiles.clear,
]);

/// Creates the crash reporter and routes uncaught errors to it. The guest's
/// preference is read before anything can be sent, and mock mode never
/// reaches Crashlytics (contracts/crash-reporting.md). Remote mode needs
/// Firebase to be initialized first.
@visibleForTesting
Future<CrashReporter> startCrashReporting({
  required BackendMode backendMode,
  required String flavor,
  required AppSettingsStore store,
  required AppLogger logger,
  CrashlyticsClient Function() client = FirebaseCrashlyticsClient.new,
  bool release = kReleaseMode,
}) async {
  final CrashReporter reporter;
  if (backendMode == BackendMode.mock) {
    reporter = const NoopCrashReporter();
  } else {
    reporter = CrashlyticsCrashReporter(client: client(), flavor: flavor);
    try {
      await reporter.setEnabled((await store.read()).crashReportsEnabled);
    } on Object catch (error) {
      // The app starts anyway; the reporter stays off.
      logger.warning('Crash reporting did not start: ${error.runtimeType}');
    }
  }
  _routeErrors(logger, reporter, release: release);
  ErrorMapper.reporter = reporter;
  return reporter;
}

void _routeErrors(
  AppLogger logger,
  CrashReporter reporter, {
  bool release = kReleaseMode,
}) {
  FlutterError.onError = (details) {
    logger.error('${RedactedError(details.exception)}\n${details.stack}');
    reporter.record(
      details.exception,
      details.stack ?? StackTrace.current,
      fatal: true,
    );
    // The framework's own dump prints the raw message, even in release.
    if (!release) FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    logger.error('${RedactedError(error)}\n$stack');
    reporter.record(error, stack, fatal: true);
    return true;
  };
}

/// The repositories the app runs on, chosen by `BACKEND_MODE`
/// (Guest Plan §2.6). Screens only see the interfaces.
typedef _Backend = ({
  AppConfigSource config,
  AuthRepository auth,
  PushTokenSource pushTokens,
  DeviceTokenRepository devices,
  SessionEventSource sessionEvents,
  ListingsRepository listings,
  BookingsRepository bookings,
  BookingFlowRepository bookingFlow,
  NotificationsRepository notifications,
  NotificationSignalSource signals,
  SecureStore secureStore,
  DeviceIdentity deviceIdentity,
  PhoneVerificationRepository phoneVerification,
  MockBookingServer? mockServer,
  StayRepository stay,
  MockStayServer? mockStay,
  ReviewsWriteRepository reviews,
  SupportRepository support,
  MockSupportServer? mockSupport,
  AccountRepository account,
  MockAccountServer? mockAccount,
  PrivateFileUploader uploader,
  PushMessageSource pushes,
  NotificationPermission permission,
});

Future<_Backend> _remoteBackend(EnvConfig environment) async {
  // Play Integrity / App Attest protect the WhatsApp OTP send route (R3);
  // debug builds use the debug providers so emulators can run.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleAppAttestWithDeviceCheckFallbackProvider(),
  );
  final userAgent = await UserAgentBuilder.fromPlatform().build();
  await Supabase.initialize(
    url: environment.supabaseUrl,
    publishableKey: environment.supabaseAnonKey,
    authOptions: FlutterAuthClientOptions(localStorage: SecureSessionStorage()),
    headers: {'User-Agent': userAgent},
    httpClient: RequestIdClient(),
  );
  final client = Supabase.instance.client;
  Future<dynamic> rpc(String fn, Map<String, dynamic> params) =>
      client.rpc<dynamic>(fn, params: params);
  final deviceIdentity = platformDeviceIdentity();
  final dio = createNodeDio(
    baseUrl: environment.nodeApiBaseUrl,
    tokens: SupabaseTokenSource(client),
    deviceIdentity: deviceIdentity,
    attestation: const FirebaseAppAttestation(),
    userAgent: userAgent,
  );
  final socialCredentials = GoogleAppleCredentialSource(
    serverClientId: environment.googleServerClientId,
    iosClientId: environment.googleIosClientId,
  );
  return (
    config: AppConfigRepository(client),
    auth: SupabaseAuthRepository(
      SupabasePhoneAuthClient(client.auth),
      ProfileRepository(client),
      socialCredentials: socialCredentials,
    ),
    pushTokens: FirebasePushTokenSource(),
    devices: DeviceRepository(client),
    sessionEvents: SupabaseSessionEventSource(client.auth),
    listings: SupabaseListingsRepository(rpc: rpc),
    bookings: SupabaseBookingsRepository(rpc: rpc),
    bookingFlow: SupabaseBookingFlowRepository(
      rpc: rpc,
      node: FallbackClient(dio),
    ),
    notifications: SupabaseNotificationsRepository(rpc: rpc),
    signals: SupabaseNotificationSignalSource(client),
    secureStore: FlutterSecureStore(),
    deviceIdentity: deviceIdentity,
    phoneVerification: SupabasePhoneVerificationRepository(
      rpc: rpc,
      node: FallbackClient(dio),
      // common_verify_otp may answer with the profile shape alone; the
      // session is the identity then (review fix 1).
      currentUserId: () => client.auth.currentUser?.id,
    ),
    mockServer: null,
    stay: SupabaseStayRepository(rpc: rpc, node: FallbackClient(dio)),
    mockStay: null,
    reviews: SupabaseReviewsWriteRepository(rpc: rpc),
    support: SupabaseSupportRepository(
      rpc: rpc,
      live: SupabaseCaseLiveChannel(client),
    ),
    mockSupport: null,
    account: SupabaseAccountRepository(
      rpc: rpc,
      node: FallbackClient(dio),
      signInAgain: (password) async {
        final email = client.auth.currentUser?.email;
        if (email == null) return;
        await client.auth.signInWithPassword(email: email, password: password);
      },
    ),
    mockAccount: null,
    uploader: PrivateFileUploader(
      signer: GeneratedUploadSigner(FallbackClient(dio)),
      putClient: DioRawPutClient(),
    ),
    pushes: FirebasePushMessageSource(),
    permission: FirebaseNotificationPermission(),
  );
}

/// In-memory backend: no Supabase, Node, or Firebase connection.
_Backend _mockBackend() {
  final rawListings = MockListingsRepository();
  final signals = ControllableNotificationSignalSource();
  // The server reads the raw fixtures; everyone else sees the listings
  // mock with the Home feed's upcoming booking filled from the bookings
  // fixtures (FR-026).
  final server = MockBookingServer(listings: rawListings, signals: signals);
  final stay = MockStayServer(bookings: server);
  final secureStore = InMemorySecureStore();
  final listings = MockHomeFeedWithBookings(
    inner: rawListings,
    server: server,
  );
  final auth = MockAuthRepository();
  final accountServer = MockAccountServer(auth: auth);
  final pushes = MockPushMessageSource();
  final support = MockSupportServer(
    onStaffReply: (caseId) {
      unawaited(
        server.notifyGuest(
          'support.staff_replied',
          caseId,
          entityType: 'support_case',
          category: 'support',
        ),
      );
      if (accountServer.pushEnabled('support')) {
        pushes.emitForeground(
          PushMessage(type: 'support.staff_replied', targetId: caseId),
        );
      }
    },
  );
  // The same stable mock id feeds the OTP send-limit device key (US5).
  const deviceIdentity = MemoryDeviceIdentity();
  return (
    config: const MockAppConfigSource(),
    auth: auth,
    pushTokens: const NoopPushTokenSource(),
    devices: MockDeviceTokenRepository(),
    sessionEvents: const NoopSessionEventSource(),
    listings: listings,
    bookings: server,
    bookingFlow: server,
    notifications: server,
    signals: signals,
    secureStore: secureStore,
    deviceIdentity: deviceIdentity,
    phoneVerification: MockPhoneVerificationRepository(
      auth: auth,
      deviceIdentity: deviceIdentity,
    ),
    mockServer: server,
    stay: stay,
    mockStay: stay,
    reviews: MemoryReviewsWriteRepository(bookings: server),
    support: support,
    mockSupport: support,
    account: accountServer,
    mockAccount: accountServer,
    uploader: PrivateFileUploader(
      signer: _MockUploadSigner(onSigned: support.registerDraftAttachment),
      putClient: const _MockRawPutClient(),
    ),
    pushes: pushes,
    permission: FakeNotificationPermission(),
  );
}

/// Signs uploads in mock mode and records each one against its draft, like the
/// real sign endpoint does server-side, so [MockSupportServer.createCase]
/// accepts the draft's attachments instead of answering NOT_FOUND.
final class _MockUploadSigner implements UploadSigner {
  const _MockUploadSigner({required this.onSigned});

  final void Function(String draftId, String attachmentId) onSigned;

  @override
  Future<UploadSignResponse> sign(UploadSignRequest request) async {
    final attachmentId = 'mock-${DateTime.now().microsecondsSinceEpoch}';
    onSigned(request.entityId, attachmentId);
    return UploadSignResponse(
      attachmentId: attachmentId,
      uploadUrl: Uri.parse('https://mock.invalid/upload'),
    );
  }
}

final class _MockRawPutClient implements RawPutClient {
  const _MockRawPutClient();

  @override
  Future<void> put({
    required Uri url,
    required String filePath,
    required String mime,
    required int sizeBytes,
    required CancelToken cancelToken,
    required void Function(int sent, int total) onProgress,
  }) async {
    if (cancelToken.isCancelled) return;
    onProgress(sizeBytes, sizeBytes);
  }
}
