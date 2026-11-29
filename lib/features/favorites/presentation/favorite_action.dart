import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/listings/domain/listing_card.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

void toggleFavorite(BuildContext context, ListingCard card) {
  if (context.read<AuthCubit>().state is! SignedIn) {
    final origin = GoRouterState.of(context).uri.toString();
    unawaited(
      context.push<void>(
        Uri(
          path: AppRoutes.login,
          queryParameters: {'from': origin, 'cancelTo': origin},
        ).toString(),
      ),
    );
    return;
  }
  final favorites = context.read<FavoritesCubit>();
  unawaited(_saveFavorite(context, () => favorites.toggle(card)));
}

/// Removes a saved apartment that no longer has a card to toggle.
void removeFavorite(BuildContext context, String propertyId) {
  final favorites = context.read<FavoritesCubit>();
  unawaited(_saveFavorite(context, () => favorites.remove(propertyId)));
}

Future<void> _saveFavorite(
  BuildContext context,
  Future<void> Function() save,
) async {
  // Read before saving: the tapped card leaves the list at once on removal.
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context).favoriteSaveFailed;
  try {
    await save();
  } on Object {
    if (!messenger.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
