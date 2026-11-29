import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/money/money.dart';
import 'package:on_air/design_system/components/property_card.dart';
import 'package:on_air/design_system/components/state_views.dart';
import 'package:on_air/design_system/components/unavailable_property_card.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/features/favorites/presentation/favorite_action.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/listings/domain/listing_card.dart';
import 'package:on_air/features/property/presentation/property_navigation.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

final class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorites),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(
            Directionality.of(context) == TextDirection.rtl
                ? AppIcons.chevronRight
                : AppIcons.chevronLeft,
          ),
          onPressed: () => context.go(AppRoutes.home),
        ),
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          final entries = state.entries;
          if (state.loading && entries.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error && entries.isEmpty) {
            return ErrorView(
              message: l10n.favoritesLoadFailed,
              onRetry: () => context.read<FavoritesCubit>().refresh(),
            );
          }
          if (entries.isEmpty) {
            return EmptyView(
              icon: AppIcons.favoriteBorder,
              message: l10n.favoritesEmpty,
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<FavoritesCubit>().refresh(),
            child: ListView.builder(
              // A single short card must still allow pull to refresh.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.fromSTEB(
                Dimens.screenSide,
                Dimens.space16,
                Dimens.screenSide,
                Dimens.space32,
              ),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final busy = state.isBusy(entry.id) || state.loading;
                final card = entry.card;
                return Padding(
                  key: ValueKey(entry.id),
                  padding: const EdgeInsetsDirectional.only(
                    bottom: Dimens.space16,
                  ),
                  child: card == null
                      ? UnavailablePropertyCard(
                          label: l10n.favoritesUnavailable,
                          busy: busy,
                          onRemove: () => removeFavorite(context, entry.id),
                        )
                      : _FavoriteCard(card: card, busy: busy),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

final class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.card, required this.busy});

  final ListingCard card;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final heroTag = 'listing-fav-${card.id}';
    return PropertyCard(
      title: card.title,
      subtitle: '${card.areaName} • ${card.cityName}',
      imageVariants: card.cover?.variants ?? const [],
      priceText: l10n.nightlyPrice(
        MoneyFormatter().format(card.nightlyPrice),
      ),
      ratingText: card.ratingAvg?.toStringAsFixed(1),
      ratingSemantics: card.ratingAvg == null
          ? null
          : l10n.ratingSemantics(
              card.ratingAvg!.toStringAsFixed(1),
              card.reviewCount,
            ),
      isFavorite: true,
      favoriteBusy: busy,
      onFavoriteTap: () => toggleFavorite(context, card),
      heroTag: heroTag,
      onTap: () => openPropertyDetails(
        context,
        AppRoutes.property(card.id),
        extra: PropertyHeroArg(
          variants: card.cover?.variants,
          heroTag: heroTag,
        ),
      ),
    );
  }
}
