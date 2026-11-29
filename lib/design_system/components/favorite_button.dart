import 'package:flutter/material.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/motion/app_motion.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// The 48×48 heart beside a listing card's content.
final class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    required this.isFavorite,
    required this.busy,
    required this.onTap,
    super.key,
  });

  final bool isFavorite;

  /// Disables the button while a save or removal is in flight.
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return SizedBox.square(
      dimension: Dimens.minTouchTarget,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: IconButton(
          onPressed: busy ? null : onTap,
          icon: AnimatedSwitcher(
            duration: AppMotion.resolve(context, AppMotion.fast),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isFavorite ? AppIcons.favorite : AppIcons.favoriteBorder,
              key: ValueKey(isFavorite),
              color: colors['favorite'],
            ),
          ),
          tooltip: isFavorite ? l10n.favoriteRemove : l10n.favoriteAdd,
        ),
      ),
    );
  }
}
