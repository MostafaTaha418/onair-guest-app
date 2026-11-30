import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/settings/app_settings_cubit.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/core/config/app_config.dart';
import 'package:on_air/core/config/app_config_repository.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/design_system/components/settings_row.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/account/presentation/account_screen.dart';
import 'package:on_air/features/account/presentation/widgets/crash_reports_row.dart';
import 'package:on_air/features/account_gate/application/sign_out_service.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/auth_repository.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/support/domain/support_repository.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_app_config_repository.dart';
import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/fake_support_repository.dart';
import '../../../helpers/recording_crash_reporter.dart';

class _AuthRepository extends Fake implements AuthRepository {
  @override
  Stream<GuestAccount?> get authStateChanges => const Stream.empty();
}

class _NoopSignOut extends Fake implements SignOutCoordinator {}

/// Preferences whose writes can be held back or refused.
class _Preferences extends Fake implements SharedPreferences {
  bool? stored;
  Duration writeDelay = Duration.zero;
  bool refuseWrites = false;
  bool throwOnWrite = false;
  final writes = <bool>[];

  @override
  bool? getBool(String key) => stored;

  @override
  String? getString(String key) => null;

  @override
  Future<bool> setBool(String key, bool value) async {
    expect(key, AppSettingsStore.crashReportsKey);
    writes.add(value);
    if (writeDelay > Duration.zero) await Future<void>.delayed(writeDelay);
    if (throwOnWrite) throw StateError('disk full');
    if (refuseWrites) return false;
    stored = value;
    return true;
  }
}

void main() {
  late AppLocalizations ar;
  late AppLocalizations en;
  late _Preferences preferences;
  late RecordingCrashReporter reporter;

  setUpAll(() async {
    ar = await AppLocalizations.delegate.load(const Locale('ar'));
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  setUp(() {
    preferences = _Preferences();
    reporter = RecordingCrashReporter();
  });

  Widget providers(Widget child) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AppSettingsStore>.value(
        value: AppSettingsStore(preferences: () async => preferences),
      ),
      RepositoryProvider<CrashReporter>.value(value: reporter),
    ],
    child: child,
  );

  Widget app(Widget home, {Locale locale = const Locale('ar')}) => MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: OnAirTheme.light,
    home: home,
  );

  Future<void> pumpRow(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) async {
    await tester.pumpWidget(
      providers(
        app(
          const Scaffold(body: SettingsGroup(children: [CrashReportsRow()])),
          locale: locale,
        ),
      ),
    );
    await tester.pump();
  }

  Switch toggle(WidgetTester tester) => tester.widget(find.byType(Switch));

  testWidgets('is on by default, with its Arabic and English copy', (
    tester,
  ) async {
    await pumpRow(tester);
    expect(ar.accountCrashReports, 'إرسال تقارير الأعطال');
    expect(find.text(ar.accountCrashReports), findsOneWidget);
    expect(find.text(ar.accountCrashReportsHint), findsOneWidget);
    expect(toggle(tester).value, isTrue);

    await pumpRow(tester, locale: const Locale('en'));
    await tester.pumpAndSettle();
    expect(en.accountCrashReports, 'Send crash reports');
    expect(find.text(en.accountCrashReports), findsOneWidget);
  });

  testWidgets('shows a stored opt-out', (tester) async {
    preferences.stored = false;
    await pumpRow(tester);
    expect(toggle(tester).value, isFalse);
    expect(preferences.writes, isEmpty);
    expect(reporter.enabled, isEmpty);
  });

  testWidgets('tapping the row or the switch saves and applies the choice', (
    tester,
  ) async {
    await pumpRow(tester);

    await tester.tap(find.text(ar.accountCrashReports));
    await tester.pumpAndSettle();
    expect(preferences.writes, [false]);
    expect(reporter.enabled, [false]);
    expect(toggle(tester).value, isFalse);

    await tester.tapAt(tester.getCenter(find.byType(Switch)));
    await tester.pumpAndSettle();
    expect(preferences.writes, [false, true]);
    expect(reporter.enabled, [false, true]);
    expect(toggle(tester).value, isTrue);
  });

  testWidgets('is disabled while the write is pending', (tester) async {
    preferences.writeDelay = const Duration(seconds: 1);
    await pumpRow(tester);

    await tester.tap(find.text(ar.accountCrashReports));
    await tester.pump();
    expect(toggle(tester).onChanged, isNull);
    expect(
      tester.widget<SettingsRow>(find.byType(SettingsRow)).enabled,
      isFalse,
    );

    await tester.tap(find.text(ar.accountCrashReports));
    await tester.tapAt(tester.getCenter(find.byType(Switch)));
    await tester.pump(const Duration(milliseconds: 500));
    expect(preferences.writes, [false]);
    expect(reporter.enabled, isEmpty);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(preferences.writes, [false]);
    expect(reporter.enabled, [false]);
    expect(toggle(tester).onChanged, isNotNull);
  });

  for (final refused in [true, false]) {
    testWidgets(
      'a ${refused ? 'refused' : 'throwing'} write reverts and says so',
      (tester) async {
        preferences
          ..refuseWrites = refused
          ..throwOnWrite = !refused;
        await pumpRow(tester);

        await tester.tap(find.text(ar.accountCrashReports));
        await tester.pump();
        await tester.pump();

        expect(toggle(tester).value, isTrue);
        expect(toggle(tester).onChanged, isNotNull);
        expect(reporter.enabled, isEmpty);
        expect(find.text(ar.errorUnexpectedNoRef), findsOneWidget);
      },
    );
  }

  testWidgets('a saved choice stays when the reporter fails', (tester) async {
    reporter.failSetEnabled = true;
    await pumpRow(tester);

    await tester.tap(find.text(ar.accountCrashReports));
    await tester.pump();
    await tester.pump();

    expect(preferences.stored, isFalse);
    expect(toggle(tester).value, isFalse);
    expect(find.text(ar.errorUnexpectedNoRef), findsOneWidget);
  });

  testWidgets('the choice still applies when the guest leaves mid-write', (
    tester,
  ) async {
    preferences.writeDelay = const Duration(seconds: 1);
    await pumpRow(tester);
    await tester.tap(find.text(ar.accountCrashReports));
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));

    expect(reporter.enabled, [false]);
  });

  testWidgets('exposes one labelled switch to a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpRow(tester);

    expect(
      tester.getSemantics(find.text(ar.accountCrashReports)),
      isSemantics(
        label: '${ar.accountCrashReports}\n${ar.accountCrashReportsHint}',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );

    await tester.tap(find.text(ar.accountCrashReports));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text(ar.accountCrashReports)),
      isSemantics(hasToggledState: true, isToggled: false),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  Future<void> pumpAccount(
    WidgetTester tester, {
    required bool signedIn,
  }) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final connectivity = FakeConnectivity();
    addTearDown(connectivity.dispose);
    final connectivityCubit = connectivity.createCubit();
    addTearDown(connectivityCubit.close);
    final auth = AuthCubit(
      _AuthRepository(),
      signOutCoordinator: _NoopSignOut(),
    );
    addTearDown(auth.close);
    if (signedIn) {
      auth.applyAccount(
        GuestAccount(
          id: 'id',
          status: AccountStatus.active,
          phone: '+201012345678',
          phoneVerified: true,
          authProviders: const {AuthProvider.email},
        ),
      );
    }
    final settings = AppSettingsCubit.seeded(
      const AppSettings(),
    );
    addTearDown(settings.close);
    await tester.pumpWidget(
      providers(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<SupportRepository>.value(
              value: FakeSupportRepository(),
            ),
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
              BlocProvider<AuthCubit>.value(value: auth),
              BlocProvider<AppSettingsCubit>.value(value: settings),
              BlocProvider<ConnectivityCubit>.value(value: connectivityCubit),
            ],
            child: app(const AccountScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final signedIn in [true, false]) {
    testWidgets(
      'is the last General row for a ${signedIn ? 'signed-in guest' : 'visitor'}',
      (tester) async {
        await pumpAccount(tester, signedIn: signedIn);

        final general = tester.widget<SettingsGroup>(
          find.byWidgetPredicate(
            (widget) =>
                widget is SettingsGroup &&
                widget.label == ar.accountSectionGeneral,
          ),
        );
        expect(general.children.last, isA<CrashReportsRow>());
        expect(find.text(ar.accountCrashReports), findsOneWidget);
      },
    );
  }
}
