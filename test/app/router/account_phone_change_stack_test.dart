import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/app_router.dart';
import 'package:on_air/app/router/auth_router_refresh.dart';
import 'package:on_air/app/settings/app_settings_cubit.dart';
import 'package:on_air/core/config/app_config.dart';
import 'package:on_air/core/config/app_config_repository.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/payments/in_app_browser.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/auth_repository.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/phone_verification/domain/phone_verification_repository.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/notifications/presentation/unread_count_cubit.dart';
import 'package:on_air/features/search/domain/last_search_store.dart';
import 'package:on_air/features/search/presentation/search_cubit.dart';
import 'package:on_air/features/support/domain/support_repository.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../helpers/fake_app_config_repository.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_booking_backend.dart';
import '../../helpers/fake_connectivity.dart';
import '../../helpers/fake_in_app_browser.dart';
import '../../helpers/fake_listings_repository.dart';
import '../../helpers/fake_support_repository.dart';
import '../../helpers/pump_until_found.dart';

final class _ChangeRepository implements PhoneVerificationRepository {
  @override
  Future<String> start(
    PhoneVerificationDraft draft,
    PhoneVerificationPurpose purpose,
  ) async {
    expect(purpose, PhoneVerificationPurpose.change);
    return 'challenge-change';
  }

  @override
  Future<WhatsAppChallenge> send(String challengeId) async {
    final now = DateTime.now().toUtc();
    return WhatsAppChallenge(
      challengeId: challengeId,
      maskedPhone: '+20 10•• ••• 432',
      expiresAt: now.add(const Duration(minutes: 10)),
      window: SendWindow(serverTime: now, receivedAt: now),
    );
  }

  @override
  Future<(DeliveryStatus, DeliveryFailure?, SendWindow)> status(
    String challengeId,
  ) async {
    final now = DateTime.now().toUtc();
    return (
      DeliveryStatus.delivered,
      null,
      SendWindow(serverTime: now, receivedAt: now),
    );
  }

  @override
  Future<GuestAccount> verify(String challengeId, String code) async {
    expect(code, '123456');
    // The server's answer: the same account with the NEW confirmed number.
    return GuestAccount(
      id: 'account-guest',
      status: AccountStatus.active,
      phone: '+201098765432',
      phoneVerified: true,
      email: 'legacy@onair.test',
      emailVerified: true,
      fullName: 'Legacy Guest',
      authProviders: const {AuthProvider.google},
      acceptedTermsVersion: 'v1',
    );
  }
}

void main() {
  testWidgets('a change-number success leaves no empty form on the stack', (
    tester,
  ) async {
    CairoTime.initialize();
    final auth = FakeAuthRepository()
      ..account = GuestAccount(
        id: 'account-guest',
        status: AccountStatus.active,
        phone: '+201012340000',
        phoneVerified: true,
        email: 'legacy@onair.test',
        emailVerified: true,
        fullName: 'Legacy Guest',
        authProviders: const {AuthProvider.google},
        acceptedTermsVersion: 'v1',
      );
    final authCubit = AuthCubit(auth);
    await authCubit.restore();
    final searchCubit = SearchCubit(
      repo: FakeListingsRepository(),
      lastSearch: LastSearchStore(),
      connectivity: FakeConnectivity().createCubit(),
    );
    final backend = FakeBookingBackend();
    final unread = UnreadCountCubit(
      notifications: backend.server,
      signals: backend.signals,
    );
    final connectivity = FakeConnectivity().createCubit();
    final settings = AppSettingsCubit.seeded(const AppSettings());
    final refresh = AuthRouterRefresh(authCubit);
    addTearDown(refresh.dispose);
    late final GoRouter router;
    addTearDown(() async {
      await searchCubit.close();
      await authCubit.close();
      await settings.close();
      await unread.close();
      await connectivity.close();
      router.dispose();
    });
    router = createAppRouter(
      refreshListenable: refresh,
      authCubit: authCubit,
      searchCubit: searchCubit,
    )..go('/account');

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AuthRepository>.value(value: auth),
          RepositoryProvider<PhoneVerificationRepository>.value(
            value: _ChangeRepository(),
          ),
          RepositoryProvider<SupportRepository>.value(
            value: FakeSupportRepository(),
          ),
          RepositoryProvider<InAppBrowser>.value(value: FakeInAppBrowser()),
          RepositoryProvider<AppConfigSource>.value(
            value: FakeAppConfigRepository(
              const AppConfig(
                minSupportedBuildAndroid: 1,
                minSupportedBuildIos: 1,
                supportPhone: '+201000000000',
                currentTermsVersion: 'v1',
              ),
            ),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<SearchCubit>.value(value: searchCubit),
            BlocProvider<AppSettingsCubit>.value(value: settings),
            BlocProvider<UnreadCountCubit>.value(value: unread),
            BlocProvider<ConnectivityCubit>.value(value: connectivity),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: OnAirTheme.light,
            darkTheme: OnAirTheme.dark,
          ),
        ),
      ),
    );
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('account-phone-row')),
    );

    // A quick double tap on «تغيير» must open one form, not two.
    await tester.tap(find.byKey(const ValueKey('account-change-phone')));
    await tester.tap(find.byKey(const ValueKey('account-change-phone')));
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('confirm-phone-field')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('confirm-phone-field')),
      '01098765432',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('confirm-phone-continue')));
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('whatsapp-otp-field')),
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('whatsapp-otp-field')),
        matching: find.byType(TextField),
      ),
      '123456',
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(find.byKey(const ValueKey('confirm-phone-field')), findsNothing);
    expect(find.byKey(const ValueKey('account-phone-row')), findsOneWidget);
    expect(router.state.uri.path, '/account');
  });
}
