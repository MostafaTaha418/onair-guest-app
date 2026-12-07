import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/config/app_config.dart';
import 'package:on_air/features/account/presentation/account_suspended_screen.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../../helpers/fake_app_config_repository.dart';
import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';

/// Backend #104: a role can be suspended or deleted on its own, so the tenant
/// app tells those two states apart.
void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ar'));
  });

  Future<void> pump(WidgetTester tester, AccountStatus status) async {
    final auth = FakeAuthRepository()
      ..account = GuestAccount(
        id: 'guest',
        status: status,
        email: 'guest@example.com',
      );
    final cubit = AuthCubit(auth);
    await cubit.restore();
    addTearDown(cubit.close);
    addTearDown(auth.dispose);
    await tester.pumpOnAirApp(
      const AccountSuspendedScreen(),
      authRepository: auth,
      authCubit: cubit,
      appConfigRepository: FakeAppConfigRepository(
        const AppConfig(
          minSupportedBuildAndroid: 1,
          minSupportedBuildIos: 1,
          supportPhone: '+201000000000',
          currentTermsVersion: 'mock-terms-1',
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a suspended account says it is suspended', (tester) async {
    await pump(tester, AccountStatus.suspended);
    expect(find.text(l10n.errorAccountSuspended), findsOneWidget);
    expect(find.text(l10n.accountGuestDeleted), findsNothing);
  });

  testWidgets('a deleted guest role says it was deleted', (tester) async {
    await pump(tester, AccountStatus.deleted);
    expect(find.text(l10n.accountGuestDeleted), findsOneWidget);
    expect(find.text(l10n.errorAccountSuspended), findsNothing);
  });
}
