import 'package:flutter/material.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

final class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Dimens.space16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 24, width: 160, color: context.colors['detailCard']),
        const SizedBox(height: Dimens.space16),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: context.colors['detailCard'],
            borderRadius: BorderRadius.circular(Dimens.radiusCard),
          ),
        ),
        const SizedBox(height: Dimens.space16),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: context.colors['detailCard'],
            borderRadius: BorderRadius.circular(Dimens.radiusCard),
          ),
        ),
      ],
    ),
  );
}

final class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.icon,
    required this.message,
    this.action,
    super.key,
  });
  final IconData icon;
  final String message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 48, color: context.colors.textSecondary),
        const SizedBox(height: Dimens.space12),
        Text(message, textAlign: TextAlign.center),
        ?action,
      ],
    ),
  );
}

final class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    required this.onRetry,
    this.referenceNumber,
    super.key,
  });
  final String message;
  final VoidCallback onRetry;
  final String? referenceNumber;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.errorOutline,
            size: 48,
            color: context.colors.errorText,
          ),
          Text(message, textAlign: TextAlign.center),
          if (referenceNumber != null)
            Text(l10n.referenceNumber(referenceNumber!)),
          TextButton(
            // The accent link color stays readable on dark backgrounds.
            style: TextButton.styleFrom(
              foregroundColor: context.colors['textAccent'],
            ),
            onPressed: onRetry,
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

/// Keeps [OfflineBanner] above the app rather than over it, so a screen's
/// title and back button stay reachable offline. The tree keeps its shape
/// either way: the screens under it are never rebuilt from scratch.
final class OfflineBannerFrame extends StatelessWidget {
  const OfflineBannerFrame({
    required this.offline,
    required this.child,
    super.key,
  });

  final bool offline;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (offline) const OfflineBanner() else const SizedBox.shrink(),
      Expanded(
        // The banner holds the status bar inset while it shows.
        child: MediaQuery.removePadding(
          context: context,
          removeTop: offline,
          child: _AppStrip(shown: offline, child: child),
        ),
      ),
    ],
  );
}

/// Tells the screens below whether [OfflineBannerFrame] shows its strip.
final class _AppStrip extends InheritedWidget {
  const _AppStrip({required this.shown, required super.child});

  final bool shown;

  @override
  bool updateShouldNotify(_AppStrip oldWidget) => shown != oldWidget.shown;
}

/// A screen's own offline strip, for what only the screen knows (a request
/// that failed while the device reports a connection). It stays out of the
/// way while the app-wide strip already says it.
final class ScreenOfflineBanner extends StatelessWidget {
  const ScreenOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final shown =
        context.dependOnInheritedWidgetOfExactType<_AppStrip>()?.shown ?? false;
    return shown ? const SizedBox.shrink() : const OfflineBanner();
  }
}

final class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context) => Material(
    color: context.colors['warningContainer'],
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(Dimens.space8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(AppIcons.wifiOff, color: context.colors['onWarningContainer']),
            const SizedBox(width: Dimens.space8),
            Text(
              AppLocalizations.of(context).offline,
              style: TextStyle(color: context.colors['onWarningContainer']),
            ),
          ],
        ),
      ),
    ),
  );
}
