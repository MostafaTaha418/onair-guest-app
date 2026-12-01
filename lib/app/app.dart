import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/app_router.dart';
import 'package:on_air/app/router/auth_router_refresh.dart';
import 'package:on_air/app/router/incoming_links.dart';
import 'package:on_air/app/router/link_parser.dart';
import 'package:on_air/app/router/notification_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/app/settings/app_settings_cubit.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/core/config/app_config_repository.dart';
import 'package:on_air/core/config/version_gate.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/core/payments/in_app_browser.dart';
import 'package:on_air/core/push/push_messages.dart';
import 'package:on_air/core/realtime/notification_signal.dart';
import 'package:on_air/core/session/session_heartbeat.dart';
import 'package:on_air/design_system/components/state_views.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/account/domain/account_repository.dart';
import 'package:on_air/features/account_gate/application/device_registration_service.dart';
import 'package:on_air/features/account_gate/application/personal_data_resetter.dart';
import 'package:on_air/features/account_gate/application/sign_out_service.dart';
import 'package:on_air/features/account_gate/presentation/session_listener.dart';
import 'package:on_air/features/auth/domain/auth_repository.dart';
import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/booking/data/mock_in_app_browser.dart';
import 'package:on_air/features/booking/data/payment_attempt_store.dart';
import 'package:on_air/features/booking/domain/booking_flow_repository.dart';
import 'package:on_air/features/booking/presentation/payment_attempt_cubit.dart';
import 'package:on_air/features/bookings/data/mock_booking_server.dart';
import 'package:on_air/features/bookings/domain/bookings_repository.dart';
import 'package:on_air/features/bookings/presentation/unfinished_payment_cubit.dart';
import 'package:on_air/features/favorites/data/memory_favorites_repository.dart';
import 'package:on_air/features/favorites/domain/favorites_repository.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';
import 'package:on_air/features/notifications/domain/notifications_repository.dart';
import 'package:on_air/features/notifications/presentation/in_app_notification_banner.dart';
import 'package:on_air/features/notifications/presentation/unread_count_cubit.dart';
import 'package:on_air/features/reviews/data/memory_reviews_write_repository.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';
import 'package:on_air/features/search/domain/last_search_store.dart';
import 'package:on_air/features/search/presentation/search_cubit.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

final class OnAirApp extends StatefulWidget {
  const OnAirApp({
    this.connectivityCubit,
    this.signOutCoordinator,
    this.sessionEventSource,
    this.personalDataResetter,
    this.deviceRegistrationService,
    this.uriLinkSource,
    this.linkDomain,
    this.versionGate,
    this.inAppBrowser,
    this.pushMessages,
    this.favoritesRepository,
    this.reviewsRepository,
    this.appSettingsStore,
    this.syncProfileLocale,
    this.heartbeat,
    super.key,
  });
  final ConnectivityCubit? connectivityCubit;
  final SignOutCoordinator? signOutCoordinator;
  final SessionEventSource? sessionEventSource;
  final PersonalDataResetter? personalDataResetter;
  final DeviceRegistrationService? deviceRegistrationService;
  final UriLinkSource? uriLinkSource;
  final String? linkDomain;

  /// Injectable for tests; production builds resolve it from
  /// `package_info_plus` and the server config.
  final VersionGate? versionGate;

  /// Injectable browser for tests; production resolves it from the backend
  /// mode (mock page or the real in-app browser).
  final InAppBrowser? inAppBrowser;

  /// Injectable push source for tests; production resolves it from the
  /// backend mode (FCM or nothing).
  final PushMessageSource? pushMessages;
  final FavoritesRepository? favoritesRepository;

  /// Production passes the backend's choice; without one, mock harnesses get
  /// the in-memory repository over their [MockBookingServer].
  final ReviewsWriteRepository? reviewsRepository;
  final AppSettingsStore? appSettingsStore;
  final Future<void> Function(String locale)? syncProfileLocale;
  final Future<void> Function()? heartbeat;
  @override
  State<OnAirApp> createState() => _OnAirAppState();
}

final class _OnAirAppState extends State<OnAirApp> {
  late final AuthCubit _authCubit;
  late final AppSettingsCubit _appSettingsCubit;
  late final ConnectivityCubit _connectivityCubit;
  late final SearchCubit _searchCubit;
  late final FavoritesCubit _favoritesCubit;
  late final AuthRouterRefresh _refresh;
  late final GoRouter _router;
  late final SessionEventSource _sessionEventSource;
  late final PersonalDataResetter _personalDataResetter;
  late final AppLogger _logger;
  late final VersionGate _versionGate;
  late final NotificationSignalSource _signals;
  late final PaymentAttemptCubit _paymentAttemptCubit;
  late final UnreadCountCubit _unreadCountCubit;
  late final UnfinishedPaymentCubit _unfinishedPaymentCubit;
  late final PushMessageSource _pushMessages;
  final ValueNotifier<PushMessage?> _banner = ValueNotifier(null);
  Timer? _bannerHideTimer;
  late final AppLifecycleListener _lifecycle;
  late InAppBrowser _browser;
  final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );
  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<PaymentAttemptState>? _paymentAttemptSubscription;
  final List<StreamSubscription<PushMessage>> _pushSubscriptions = [];
  bool _ownsVersionGate = false;
  IncomingLinks? _incomingLinks;
  late final SessionHeartbeat _sessionHeartbeat;

  @override
  void initState() {
    super.initState();
    _logger = context.read<AppLogger>();
    _signals = context.read<NotificationSignalSource>();
    _paymentAttemptCubit = PaymentAttemptCubit(
      flow: context.read<BookingFlowRepository>(),
      store: context.read<PaymentAttemptStore>(),
      browser: () => _browser,
      logger: _logger,
      crashReporter:
          context.read<CrashReporter?>() ?? const NoopCrashReporter(),
    );
    _unreadCountCubit = UnreadCountCubit(
      notifications: context.read<NotificationsRepository>(),
      signals: _signals,
    );
    _unfinishedPaymentCubit = UnfinishedPaymentCubit(
      bookings: context.read<BookingsRepository>(),
      attempts: context.read<PaymentAttemptStore>(),
    );
    // A finished attempt (success, conflict, «Try again») means the banner's
    // reason is gone — the pending tab may have changed with it.
    _paymentAttemptSubscription = _paymentAttemptCubit.stream.listen((state) {
      // Sign-out drops the attempt too, with nothing left to ask for.
      if (state is AttemptIdle && _signedIn) {
        unawaited(_unfinishedPaymentCubit.refresh());
      }
    });
    _pushMessages = _createPushSource();
    _pushSubscriptions
      ..add(
        _pushMessages.foreground.listen(_showBanner),
      )
      ..add(
        _pushMessages.opened.listen(
          (message) => _router.push(
            NotificationRouter.locationFor(message.type, '', message.targetId),
          ),
        ),
      );
    _browser = widget.inAppBrowser ?? _createBrowser();
    // Resuming the app with an open attempt means the guest came back from
    // the payment page (research R4).
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    _authCubit = AuthCubit(
      context.read<AuthRepository>(),
      signOutCoordinator: widget.signOutCoordinator,
    );
    _appSettingsCubit = AppSettingsCubit(
      store: widget.appSettingsStore ?? const AppSettingsStore(),
      loadEnglishEnabled: () async =>
          (await context.read<AppConfigSource>().load()).englishEnabled,
      isSignedIn: () => _authCubit.state is SignedIn,
      syncProfileLocale:
          widget.syncProfileLocale ??
          (locale) => context.read<AccountRepository>().updateProfile(
            locale: locale,
          ),
    );
    unawaited(_appSettingsCubit.start());
    _connectivityCubit = widget.connectivityCubit ?? ConnectivityCubit();
    _searchCubit = SearchCubit(
      repo: context.read<ListingsRepository>(),
      lastSearch: context.read<LastSearchStore>(),
      connectivity: _connectivityCubit,
    );
    _favoritesCubit = FavoritesCubit(
      repository: widget.favoritesRepository ?? MemoryFavoritesRepository(),
      listings: context.read<ListingsRepository>(),
      auth: _authCubit,
    );
    _sessionEventSource =
        widget.sessionEventSource ?? const NoopSessionEventSource();
    _personalDataResetter =
        widget.personalDataResetter ?? const NoopPersonalDataResetter();
    widget.deviceRegistrationService?.start();
    _ownsVersionGate = widget.versionGate == null;
    _versionGate = widget.versionGate ?? _createVersionGate();
    unawaited(_versionGate.check());
    _refresh = AuthRouterRefresh(_authCubit);
    _router = createAppRouter(
      refreshListenable: Listenable.merge([_refresh, _versionGate]),
      authCubit: _authCubit,
      searchCubit: _searchCubit,
      navigatorKey: _rootNavigatorKey,
      updateRequired: () => _versionGate.updateRequired,
      openStore: _openStore,
    );
    _sessionHeartbeat = SessionHeartbeat(
      heartbeat: widget.heartbeat ?? _createHeartbeat(),
      isSignedIn: () => _authCubit.state is SignedIn,
      onSessionEnded: () => _authCubit.sessionEnded(
        _router.routerDelegate.currentConfiguration.uri.toString(),
      ),
    )..start();
    // One live channel per signed-in guest (Guest Plan §12.3): open on the
    // session, close on sign-out and session end.
    _authSubscription = _authCubit.stream.listen(_onAuthStateChanged);
    unawaited(
      _initialize(context.read<AppConfigSource>()),
    );
  }

  /// The unread count and the unfinished payment belong to a signed-in guest:
  /// the server refuses them without a session.
  bool get _signedIn => _authCubit.state is SignedIn;

  void _onAuthStateChanged(AuthState state) => switch (state) {
    SignedIn(:final account) => () {
      unawaited(_signals.start(account.id));
      unawaited(_unreadCountCubit.refresh());
      unawaited(_refreshUnfinished());
      // A fresh session in the same app run must watch for revocation
      // again (the heartbeat stops permanently after one).
      _sessionHeartbeat.rearm();
    }(),
    SignedOut() || SessionEnded() => () {
      unawaited(_signals.stop());
      unawaited(_paymentAttemptCubit.newAttempt());
      _unreadCountCubit.reset();
      _unfinishedPaymentCubit.reset();
    }(),
    _ => null,
  };

  void _showBanner(PushMessage message) {
    _bannerHideTimer?.cancel();
    _banner.value = message;
    _bannerHideTimer = Timer(const Duration(seconds: 4), () {
      _banner.value = null;
    });
  }

  PushMessageSource _createPushSource() {
    if (widget.pushMessages != null) return widget.pushMessages!;
    // Harnesses that pump the app without a push source (older app tests)
    // simply never receive pushes.
    try {
      return context.read<PushMessageSource>();
    } on ProviderNotFoundException {
      return const NoopPushMessageSource();
    }
  }

  Future<void> Function() _createHeartbeat() {
    try {
      return context.read<AccountRepository>().heartbeat;
    } on ProviderNotFoundException {
      // Older isolated app harnesses do not install the account repository.
      return () async {};
    }
  }

  InAppBrowser _createBrowser() {
    // Mock mode pushes the local payment page instead of leaving the app.
    MockBookingServer? mockServer;
    try {
      mockServer = context.read<MockBookingServer?>();
    } on ProviderNotFoundException {
      mockServer = null;
    }
    if (mockServer != null) {
      return MockInAppBrowser(
        navigatorKey: _rootNavigatorKey,
        server: mockServer,
        onReturn: (bookingId) =>
            _router.go(AppRoutes.paymentReturn(bookingId: bookingId)),
      );
    }
    return const UrlLauncherInAppBrowser();
  }

  /// The reconciliation may clear a stale attempt: the in-memory state
  /// follows the store after every banner refresh (sign-in and resume).
  Future<void> _refreshUnfinished() async {
    await _unfinishedPaymentCubit.refresh();
    await _paymentAttemptCubit.syncWithStore();
  }

  void _onResume() {
    if (_signedIn) {
      unawaited(_unreadCountCubit.refresh());
      unawaited(_refreshUnfinished());
    }
    // Only an attempt the guest has not seen the verification screen for
    // still pulls them back (US6).
    final state = _paymentAttemptCubit.state;
    if (state is! AttemptOpened) return;
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    if (path == AppRoutes.paymentReturnPath) return;
    _router.go(
      AppRoutes.paymentReturn(bookingId: state.attempt.bookingId),
    );
  }

  VersionGate _createVersionGate() => VersionGate(
    configSource: context.read<AppConfigSource>(),
    installedBuildSource: () async {
      final info = await PackageInfo.fromPlatform();
      return int.tryParse(info.buildNumber);
    },
    platformResolver: () => defaultTargetPlatform,
  );

  Future<void> _openStore() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final url = _storeUrl(defaultTargetPlatform, info);
      if (url == null) return;
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } on Object catch (error) {
      _logger.warning('Could not open the store listing: $error');
    }
  }

  Future<void> _initialize(AppConfigSource configRepository) async {
    // The config read warms the cached values (version gate, support phone)
    // in parallel; the session restore must not wait for it (splash waits
    // for restore, not config). Completeness no longer depends on the local
    // terms version: the server decides it (S005, Constitution II).
    unawaited(
      configRepository.load().then<void>(
        (_) {},
        onError: (Object error) {
          _logger.warning('App config unavailable: $error');
        },
      ),
    );
    await _authCubit.restore();
    // The restored session opens the channel too (no state change may fire
    // for a restored sign-in).
    _onAuthStateChanged(_authCubit.state);
    unawaited(_sessionHeartbeat.checkNow());
    unawaited(_paymentAttemptCubit.restore());
    final source = widget.uriLinkSource;
    final domain = widget.linkDomain;
    if (source != null && domain != null && mounted) {
      _incomingLinks = IncomingLinks(
        source,
        LinkParser(domain),
        _router,
        _authCubit,
      );
      unawaited(_incomingLinks!.start());
    }
    // A cold-start push opens its screen once the router is ready; the
    // redirect handles sign-in and comes back.
    final initial = await _pushMessages.initial();
    if (initial != null && mounted) {
      unawaited(
        _router.push(
          NotificationRouter.locationFor(initial.type, '', initial.targetId),
        ),
      );
    }
  }

  @override
  void dispose() {
    _sessionHeartbeat.dispose();
    _lifecycle.dispose();
    _bannerHideTimer?.cancel();
    _banner.dispose();
    for (final subscription in _pushSubscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_unreadCountCubit.close());
    unawaited(_unfinishedPaymentCubit.close());
    unawaited(_paymentAttemptSubscription?.cancel());
    unawaited(_authSubscription?.cancel());
    unawaited(_signals.stop());
    unawaited(_incomingLinks?.close());
    unawaited(_paymentAttemptCubit.close());
    _router.dispose();
    _refresh.dispose();
    if (_ownsVersionGate) _versionGate.dispose();
    unawaited(widget.deviceRegistrationService?.close());
    if (_sessionEventSource case final SupabaseSessionEventSource source) {
      unawaited(source.close());
    }
    unawaited(_authCubit.close());
    unawaited(_appSettingsCubit.close());
    unawaited(_favoritesCubit.close());
    unawaited(_searchCubit.close());
    if (widget.connectivityCubit == null) {
      unawaited(_connectivityCubit.close());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<AuthCubit>.value(value: _authCubit),
      BlocProvider<AppSettingsCubit>.value(value: _appSettingsCubit),
      BlocProvider<FavoritesCubit>.value(value: _favoritesCubit),
      BlocProvider<ConnectivityCubit>.value(value: _connectivityCubit),
      BlocProvider<PaymentAttemptCubit>.value(value: _paymentAttemptCubit),
      BlocProvider<UnreadCountCubit>.value(value: _unreadCountCubit),
      BlocProvider<UnfinishedPaymentCubit>.value(
        value: _unfinishedPaymentCubit,
      ),
    ],
    child: MultiRepositoryProvider(
      providers: [
        RepositoryProvider<InAppBrowser>.value(value: _browser),
        // Lazy: only the review screen reads it.
        RepositoryProvider<ReviewsWriteRepository>(
          create: (context) =>
              widget.reviewsRepository ??
              MemoryReviewsWriteRepository(
                bookings: context.read<MockBookingServer?>()!,
              ),
        ),
      ],
      child: BlocBuilder<AppSettingsCubit, AppSettings>(
        builder: (context, settings) => MaterialApp.router(
          routerConfig: _router,
          locale: settings.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: OnAirTheme.light,
          darkTheme: OnAirTheme.dark,
          themeMode: settings.themeMode,
          builder: (context, child) => SessionListener(
            router: _router,
            eventSource: _sessionEventSource,
            personalDataResetter: _personalDataResetter,
            deviceRegistrationService: widget.deviceRegistrationService,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: ColoredBox(
                // Fills the area behind the system navigation bar so content
                // kept above it (via the SafeArea below) sits on the app
                // background rather than a bare black strip.
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Stack(
                  children: [
                    // App-wide bottom SafeArea: every screen's content starts
                    // above the system 3-button / gesture navigation bar.
                    if (child != null) SafeArea(top: false, child: child),
                    BlocBuilder<ConnectivityCubit, ConnectivityState>(
                      builder: (context, state) => state.isOnline
                          ? const SizedBox.shrink()
                          : const Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: OfflineBanner(),
                            ),
                    ),
                    ValueListenableBuilder<PushMessage?>(
                      valueListenable: _banner,
                      builder: (context, message, _) => message == null
                          ? const SizedBox.shrink()
                          : Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: InAppNotificationBanner(
                                message: message,
                                onOpen: (opened) {
                                  _banner.value = null;
                                  unawaited(
                                    _router.push(
                                      NotificationRouter.locationFor(
                                        opened.type,
                                        '',
                                        opened.targetId,
                                      ),
                                    ),
                                  );
                                },
                                onDismiss: () => _banner.value = null,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

String? _storeUrl(
  TargetPlatform platform,
  PackageInfo info,
) => switch (platform) {
  // The Android listing follows the applicationId set in build.gradle.kts.
  TargetPlatform.android =>
    'https://play.google.com/store/apps/details?id=${info.packageName}',
  // TODO(R14): the iOS App Store id is provisional until the listing exists;
  // the store button renders disabled meanwhile.
  TargetPlatform.iOS => null,
  _ => null,
};
