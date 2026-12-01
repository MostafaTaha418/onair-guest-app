@Tags(['golden'])
library;

import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/design_system/components/settings_row.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/features/account/presentation/widgets/crash_reports_row.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Preferences extends Fake implements SharedPreferences {
  _Preferences({required this.stored});

  final bool stored;

  @override
  bool? getBool(String key) => stored;

  @override
  String? getString(String key) => null;
}

Widget _surface({
  required bool on,
  required ThemeMode themeMode,
  required Locale locale,
  required double textScale,
  required double width,
}) => SizedBox(
  width: width,
  height: 200,
  child: RepositoryProvider<AppSettingsStore>.value(
    value: AppSettingsStore(
      preferences: () async => _Preferences(stored: on),
    ),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: OnAirTheme.light,
      darkTheme: OnAirTheme.dark,
      themeMode: themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: const Scaffold(
        body: Padding(
          padding: EdgeInsetsDirectional.all(Dimens.space16),
          child: SettingsGroup(children: [CrashReportsRow()]),
        ),
      ),
    ),
  ),
);

void main() {
  for (final on in [true, false]) {
    for (final width in [320.0, 800.0]) {
      final name = '${on ? 'on' : 'off'}_${width.toInt()}';
      unawaited(
        goldenTest(
          'crash reports row — $name',
          fileName: 'crash_reports_row_$name',
          constraints: BoxConstraints(
            maxWidth: width * 2 + 80,
            maxHeight: 2400,
          ),
          pumpBeforeTest: (tester) async {
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
          },
          builder: () => GoldenTestGroup(
            columns: 2,
            children: [
              for (final themeMode in [ThemeMode.light, ThemeMode.dark])
                for (final locale in [const Locale('ar'), const Locale('en')])
                  for (final textScale in [1.0, 1.3])
                    GoldenTestScenario(
                      name:
                          '${themeMode.name} ${locale.languageCode} '
                          '${textScale}x',
                      child: _surface(
                        on: on,
                        themeMode: themeMode,
                        locale: locale,
                        textScale: textScale,
                        width: width,
                      ),
                    ),
            ],
          ),
        ),
      );
    }
  }
}
