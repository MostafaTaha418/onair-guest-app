import 'package:flutter/material.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// Five 48×48 stars that mirror with the reading direction. The chosen stars
/// are filled, so the choice never rests on color alone.
final class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    required this.rating,
    required this.onChanged,
    super.key,
  });

  /// Null before the guest picks.
  final int? rating;

  /// Null disables every star.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final star = context.colors['star'];
    final selected = rating ?? 0;
    final select = onChanged;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (var value = 1; value <= 5; value++)
          Semantics(
            key: ValueKey('review-star-$value'),
            button: true,
            enabled: select != null,
            selected: value == rating,
            label: l10n.reviewStarLabel(value),
            excludeSemantics: true,
            onTap: select == null ? null : () => select(value),
            child: IconButton(
              constraints: const BoxConstraints.tightFor(
                width: Dimens.minTouchTarget,
                height: Dimens.minTouchTarget,
              ),
              iconSize: Dimens.space32,
              onPressed: select == null ? null : () => select(value),
              icon: Icon(
                value <= selected ? AppIcons.starRounded : AppIcons.starOutline,
                color: star,
              ),
            ),
          ),
      ],
    );
  }
}
