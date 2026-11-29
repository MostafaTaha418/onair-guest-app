import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/time/date_only_formatter.dart';
import 'package:on_air/design_system/components/star_row.dart';
import 'package:on_air/design_system/components/user_text.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/features/listings/domain/approved_review.dart';
import 'package:on_air/features/listings/domain/property_details.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// The latest three approved reviews in a calm summary card, with a link
/// to the full list.
final class PropertyReviewsSection extends StatelessWidget {
  const PropertyReviewsSection({required this.details, super.key});

  final PropertyDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.propertyReviews,
          style: context.textStyles.sectionTitle.copyWith(
            color: colors['textAccent'],
          ),
        ),
        const SizedBox(height: Dimens.space12),
        Container(
          width: double.infinity,
          padding: const EdgeInsetsDirectional.all(Dimens.space16),
          decoration: BoxDecoration(
            gradient: colors.gradient('reviews'),
            // The dark gradient ends on the page color; the border keeps the
            // card's edge.
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(Dimens.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (details.reviewCount > 0) ...[
                Row(
                  children: [
                    Icon(AppIcons.starRounded, color: colors['star'], size: 24),
                    const SizedBox(width: Dimens.space8),
                    Text(
                      details.ratingAvg?.toStringAsFixed(1) ?? '',
                      style: context.textStyles.propertyReviewScore.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: Dimens.space8),
                    Text(
                      l10n.reviewsCount(details.reviewCount),
                      // Secondary text is too faint on the gradient.
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Dimens.space16),
              ],
              if (details.latestReviews.isEmpty)
                Text(
                  l10n.reviewsNone,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                )
              else
                for (final review in details.latestReviews) ...[
                  ReviewTile(review: review, metaColor: colors.textPrimary),
                  const SizedBox(height: Dimens.space16),
                ],
            ],
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: colors['textAccent']),
          onPressed: () => context.push(AppRoutes.propertyReviews(details.id)),
          child: Text(l10n.reviewsSeeAll),
        ),
      ],
    );
  }
}

/// One approved review: stars, comment, short name, and the review date.
/// Reused by the full reviews screen (T074).
final class ReviewTile extends StatelessWidget {
  const ReviewTile({required this.review, this.metaColor, super.key});

  final ApprovedReview review;

  /// The name and date color; secondary text when null.
  final Color? metaColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final date = DateOnlyFormatter.dayMonth(
      review.createdOn,
      locale: l10n.localeName,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StarRow(
          rating: review.rating,
          semanticsLabel: l10n.reviewStarLabel(review.rating),
        ),
        if (review.comment case final comment?) ...[
          const SizedBox(height: Dimens.space4),
          UserText(
            comment,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
        const SizedBox(height: Dimens.space4),
        Text(
          // Isolated so a name never splits the date, in either direction.
          '${UserText.isolate(review.reviewerShortName)} · '
          '${UserText.isolate(date)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: metaColor ?? colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
