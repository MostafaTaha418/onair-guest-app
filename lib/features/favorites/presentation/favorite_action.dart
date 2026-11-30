import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/listings/domain/listing_card.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// Set until the sign-in a heart opened is on screen, so a second quick tap
/// cannot stack another one.
bool _openingSignIn = false;

void toggleFavorite(BuildContext context, ListingCard card) {
  if (context.read<AuthCubit>().state is! SignedIn) {
    if (_openingSignIn) return;
    _openingSignIn = true;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openingSignIn = false,
    );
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
  final l10n = AppLocalizations.of(context);
  final done = favorites.state.contains(card.id)
      ? l10n.favoriteRemovedAnnouncement
      : l10n.favoriteAddedAnnouncement;
  unawaited(_saveFavorite(context, () => favorites.toggle(card), done));
}

/// Removes a saved apartment that no longer has a card to toggle.
void removeFavorite(BuildContext context, String propertyId) {
  final favorites = context.read<FavoritesCubit>();
  unawaited(
    _saveFavorite(
      context,
      () => favorites.remove(propertyId),
      AppLocalizations.of(context).favoriteRemovedAnnouncement,
    ),
  );
}

Future<void> _saveFavorite(
  BuildContext context,
  Future<void> Function() save,
  String done,
) async {
  // Read before saving: the tapped card leaves the list at once on removal.
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context).favoriteSaveFailed;
  final view = View.of(context);
  final direction = Directionality.of(context);
  try {
    await save();
    // The heart only changes color: say what happened (specs/008 FR-020).
    unawaited(SemanticsService.sendAnnouncement(view, done, direction));
  } on Object {
    if (!messenger.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
