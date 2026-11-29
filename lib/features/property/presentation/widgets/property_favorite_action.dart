import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/favorites/presentation/favorite_action.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/listings/domain/listing_card.dart';
import 'package:on_air/features/listings/domain/property_details.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// The favorite heart on the details gallery (FR-001). It shows and changes
/// the same state as the hearts on the listing cards.
final class PropertyFavoriteAction extends StatelessWidget {
  const PropertyFavoriteAction({required this.details, super.key});

  final PropertyDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, favorites) {
        final isFavorite = favorites.contains(details.id);
        final busy = favorites.loading || favorites.isBusy(details.id);
        return IconButton(
          tooltip: isFavorite ? l10n.favoriteRemove : l10n.favoriteAdd,
          onPressed: busy
              ? null
              : () => toggleFavorite(
                  context,
                  ListingCard.fromDetails(details),
                ),
          icon: Icon(
            isFavorite ? AppIcons.favorite : AppIcons.favoriteBorder,
            color: context.colors['favorite'],
          ),
        );
      },
    );
  }
}
