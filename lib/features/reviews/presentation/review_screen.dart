import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_message.dart';
import 'package:on_air/design_system/components/booking_flow_kit.dart';
import 'package:on_air/design_system/components/on_air_text_field.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/features/reviews/presentation/review_cubit.dart';
import 'package:on_air/features/reviews/presentation/widgets/star_rating_input.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// A hint only: the server owns the real limit (FR-016), so typing past it is
/// never blocked.
const _commentHintLength = 500;

const _maxContentWidth = 480.0;

/// «قيّم إقامتك» (US2): stars, an optional comment, one send.
final class ReviewScreen extends StatefulWidget {
  const ReviewScreen({required this.bookingId, super.key});

  final String bookingId;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

final class _ReviewScreenState extends State<ReviewScreen> {
  late final TextEditingController _comment = TextEditingController(
    text: context.read<ReviewCubit>().state.comment,
  );

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  /// Back to the booking, which reloads and shows the review. A link opened
  /// straight into this screen has nothing to go back to.
  void _leave() {
    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRoutes.bookingDetails(widget.bookingId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final online = context.watch<ConnectivityCubit>().state.isOnline;
    return BlocConsumer<ReviewCubit, ReviewState>(
      listenWhen: (_, state) => state is ReviewSuccess,
      listener: (context, _) {
        // The message stays up over the booking after this screen closes.
        showFlowSnack(context, l10n.reviewThanks);
        _leave();
      },
      builder: (context, state) {
        final cubit = context.read<ReviewCubit>();
        final failure = state is ReviewFailure ? state : null;
        final submitting = state is ReviewSubmitting;
        final editable =
            !submitting &&
            state is! ReviewSuccess &&
            !(failure?.isFinal ?? false);
        return DecoratedBox(
          decoration: BoxDecoration(gradient: colors.gradient('reviews')),
          child: Scaffold(
            backgroundColor: colors.transparent,
            appBar: AppBar(
              backgroundColor: colors.transparent,
              surfaceTintColor: colors.transparent,
              foregroundColor: colors.textPrimary,
              elevation: 0,
              scrolledUnderElevation: 0,
              automaticallyImplyLeading: false,
              leading: BackButton(onPressed: _leave),
              title: Text(l10n.reviewTitle),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Dimens.screenSide,
                Dimens.space16,
                Dimens.screenSide,
                Dimens.space32,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!online) ...[
                        const FlowOfflineBanner(icon: AppIcons.wifiOff),
                        const SizedBox(height: Dimens.space12),
                      ],
                      FlowCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.reviewPrompt,
                              textAlign: TextAlign.center,
                              style: context.textStyles.sectionTitle.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: Dimens.space12),
                            StarRatingInput(
                              rating: state.rating,
                              onChanged: editable ? cubit.setRating : null,
                            ),
                            const SizedBox(height: Dimens.space20),
                            // Outside the field so it wraps instead of being
                            // cut on narrow screens with large text. A screen
                            // reader hears it as the field's name instead.
                            ExcludeSemantics(
                              child: Text(
                                l10n.reviewCommentLabel,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: colors.textPrimary),
                              ),
                            ),
                            const SizedBox(height: Dimens.space8),
                            Semantics(
                              label: l10n.reviewCommentLabel,
                              child: OnAirTextField(
                                key: const ValueKey('review-comment'),
                                controller: _comment,
                                enabled: editable,
                                onChanged: cubit.setComment,
                                minLines: 4,
                                maxLines: 8,
                                maxLength: _commentHintLength,
                                maxLengthEnforcement: MaxLengthEnforcement.none,
                                hint: l10n.reviewCommentHint,
                                hintMaxLines: 4,
                                buildCounter:
                                    (
                                      context, {
                                      required currentLength,
                                      required isFocused,
                                      required maxLength,
                                    }) => Text(
                                      l10n.reviewCommentCounter(
                                        currentLength,
                                        _commentHintLength,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color:
                                                currentLength >
                                                    _commentHintLength
                                                ? colors.errorText
                                                : colors.textSecondary,
                                          ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (failure != null) ...[
                        const SizedBox(height: Dimens.space12),
                        FlowBanner(
                          icon: AppIcons.errorOutline,
                          message: _message(failure.error, l10n),
                          tone: FlowBannerTone.warning,
                          liveRegion: true,
                        ),
                      ],
                      const SizedBox(height: Dimens.space16),
                      if (failure?.isFinal ?? false)
                        FlowButton(
                          key: const ValueKey('review-back'),
                          label: l10n.reviewBackToBooking,
                          minHeight: 52,
                          onPressed: _leave,
                        )
                      else
                        FlowButton(
                          key: const ValueKey('review-send'),
                          label: l10n.reviewSubmit,
                          minHeight: 52,
                          textSize: 16,
                          loading: submitting,
                          onPressed: online && state.canSubmit
                              ? () {
                                  FocusScope.of(context).unfocus();
                                  unawaited(cubit.submit());
                                }
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _message(ApiError error, AppLocalizations l10n) {
    // The shared NOT_FOUND text is about apartments; this is about a booking.
    if (error.code == ErrorCode.notFound) return l10n.notAvailable;
    final text = apiErrorMessage(error, l10n);
    final reference = error.requestId;
    return reference == null
        ? text
        : '$text\n${l10n.referenceNumber(reference)}';
  }
}
