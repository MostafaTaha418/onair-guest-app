import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_air/app/settings/app_settings_store.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/design_system/components/settings_row.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// «إرسال تقارير الأعطال» (specs/008 FR-012a): a device preference, shown to
/// visitors too. The stored value decides; the reporter follows it.
final class CrashReportsRow extends StatefulWidget {
  const CrashReportsRow({super.key});

  @override
  State<CrashReportsRow> createState() => _CrashReportsRowState();
}

final class _CrashReportsRowState extends State<CrashReportsRow> {
  late final AppSettingsStore _store;
  late final CrashReporter _reporter;

  /// Null until the stored value is read.
  bool? _enabled;
  bool _writing = false;

  @override
  void initState() {
    super.initState();
    _store = context.read<AppSettingsStore?>() ?? const AppSettingsStore();
    _reporter = context.read<CrashReporter?>() ?? const NoopCrashReporter();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final stored = await _store.read();
      if (mounted) setState(() => _enabled = stored.crashReportsEnabled);
    } on Object {
      // Unreadable: the row stays disabled rather than guess a choice.
    }
  }

  Future<void> _toggle() async {
    final current = _enabled;
    if (current == null || _writing) return;
    final next = !current;
    setState(() {
      _writing = true;
      _enabled = next;
    });
    var saved = false;
    var failed = false;
    try {
      await _store.writeCrashReportsEnabled(next);
      saved = true;
      // Applied even if the guest has left the screen by now.
      await _reporter.setEnabled(next);
    } on Object {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _writing = false;
      if (!saved) _enabled = current;
    });
    if (failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).errorUnexpectedNoRef),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = _enabled ?? true;
    final active = _enabled != null && !_writing;
    final platform = Theme.of(context).platform;
    // The stock Material «off» colors vanish into the cards, mostly in dark
    // mode. Apple's switch keeps its own colors.
    final offColor =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS
        ? null
        : WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? null
                : context.colors.textSecondary,
          );
    return SettingsRow(
      key: const ValueKey('account-crash-reports-row'),
      icon: AppIcons.bug,
      tone: SettingsIconTone.neutral,
      title: l10n.accountCrashReports,
      subtitle: l10n.accountCrashReportsHint,
      enabled: active,
      onTap: _toggle,
      // The whole row is the one control: the switch only shows the state.
      trailing: Semantics(
        toggled: value,
        child: ExcludeSemantics(
          child: ExcludeFocus(
            child: IgnorePointer(
              child: Switch.adaptive(
                value: value,
                thumbColor: offColor,
                trackOutlineColor: offColor,
                onChanged: active ? (_) {} : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
