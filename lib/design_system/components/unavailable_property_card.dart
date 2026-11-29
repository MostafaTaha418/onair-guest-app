import 'package:flutter/material.dart';
import 'package:on_air/design_system/components/favorite_button.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';

/// A saved apartment that is no longer published: dimmed, with no photo, name
/// or price, and leading nowhere. Only the heart acts, to remove it.
final class UnavailablePropertyCard extends StatelessWidget {
  const UnavailablePropertyCard({
    required this.label,
    required this.busy,
    required this.onRemove,
    super.key,
  });

  final String label;
  final bool busy;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors['detailCard'],
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(Dimens.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(Dimens.space16),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                AppIcons.imageNotSupportedOutlined,
                size: Dimens.space32,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(width: Dimens.space12),
            Expanded(
              child: Text(
                label,
                style: context.textStyles.propertyTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: Dimens.space12),
            FavoriteButton(isFavorite: true, busy: busy, onTap: onRemove),
          ],
        ),
      ),
    );
  }
}
