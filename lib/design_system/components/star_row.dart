import 'package:flutter/material.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';

/// A rating out of five, read only: filled and outline stars, announced to
/// screen readers as the single [semanticsLabel].
final class StarRow extends StatelessWidget {
  const StarRow({
    required this.rating,
    required this.semanticsLabel,
    this.size = Dimens.space16,
    super.key,
  });

  final int rating;
  final String semanticsLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = context.colors['star'];
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 5; star++)
            Icon(
              star <= rating ? AppIcons.starRounded : AppIcons.starOutline,
              size: size,
              color: color,
            ),
        ],
      ),
    );
  }
}
