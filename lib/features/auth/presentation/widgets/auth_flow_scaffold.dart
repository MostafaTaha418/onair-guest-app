import 'package:flutter/material.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/auth/presentation/widgets/auth_scroll_body.dart';

/// Shared visual frame for the account entry and recovery screens.
final class AuthFlowScaffold extends StatelessWidget {
  const AuthFlowScaffold({
    required this.children,
    this.topSpaceFactor = 0.35,
    this.minTopSpace = 40,
    this.maxTopSpace = 160,
    this.onBack,
    this.footer,
    super.key,
  });

  final List<Widget> children;
  final double topSpaceFactor;
  final double minTopSpace;
  final double maxTopSpace;
  final VoidCallback? onBack;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: colors.gradient('authBackground')),
      child: Scaffold(
        backgroundColor: colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: colors.transparent,
          surfaceTintColor: colors.transparent,
          elevation: 0,
          leading: onBack == null
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: onBack,
                  icon: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? AppIcons.chevronRight
                        : AppIcons.chevronLeft,
                  ),
                ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final topSpace =
                  ((constraints.maxHeight - 560) * topSpaceFactor + 40).clamp(
                    minTopSpace,
                    maxTopSpace,
                  );
              return AuthScrollBody(
                topSpace: topSpace,
                footer: footer,
                children: children,
              );
            },
          ),
        ),
      ),
    );
  }
}
