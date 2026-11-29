import 'package:flutter/material.dart';
import 'package:on_air/design_system/components/booking_flow_kit.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// The guest's own review in booking details: its moderation status as an
/// icon and words (never color alone), then the stars and the comment.
final class ReviewStatusSection extends StatelessWidget {
  const ReviewStatusSection(this.review, {super.key});

  final GuestReview review;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final (label, icon, tone) = switch (review.status) {
      ReviewStatus.pending => (
        l10n.reviewStatusPending,
        AppIcons.hourglass,
        FlowTone.info,
      ),
      ReviewStatus.published => (
        l10n.reviewStatusPublished,
        AppIcons.checkCircleLine,
        FlowTone.success,
      ),
      ReviewStatus.rejected => (
        l10n.reviewStatusRejected,
        AppIcons.xCircleLine,
        FlowTone.rejected,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FlowSectionTitle(l10n.reviewYourReview),
        const SizedBox(height: Dimens.space12),
        FlowCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MergeSemantics(
                child: Row(
                  children: [
                    FlowToneCircle(
                      icon: icon,
                      tone: tone,
                      size: 32,
                      iconSize: 18,
                    ),
                    const SizedBox(width: Dimens.space8),
                    Flexible(
                      child: FlowChip(label: label, tone: tone),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Dimens.space12),
              Semantics(
                label: l10n.reviewStarLabel(review.rating),
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var star = 1; star <= 5; star++)
                      Icon(
                        star <= review.rating
                            ? AppIcons.starRounded
                            : AppIcons.starOutline,
                        size: Dimens.space20,
                        color: colors['star'],
                      ),
                  ],
                ),
              ),
              if (review.comment case final comment?) ...[
                const SizedBox(height: Dimens.space8),
                Text(
                  comment,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
