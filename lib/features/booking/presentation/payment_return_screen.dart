import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/core/money/money.dart';
import 'package:on_air/core/time/cairo_date_time_formatter.dart';
import 'package:on_air/core/time/countdown.dart';
import 'package:on_air/design_system/components/countdown_text.dart';
import 'package:on_air/design_system/components/on_air_primary_button.dart';
import 'package:on_air/design_system/components/state_views.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/features/booking/domain/payment_attempt.dart';
import 'package:on_air/features/booking/domain/verification_outcome.dart';
import 'package:on_air/features/booking/presentation/payment_attempt_cubit.dart';
import 'package:on_air/features/booking/presentation/payment_verification_cubit.dart';
import 'package:on_air/features/bookings/domain/booking_details.dart';
import 'package:on_air/features/notifications/presentation/push_permission_coordinator.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// The screen the app lands on after the Kashier page: it waits for the
/// server (stream + polling) and shows one of four outcomes (data-model
/// §6). Link query parameters other than `booking` are ignored.
final class PaymentReturnScreen extends StatelessWidget {
  const PaymentReturnScreen({required this.bookingIdFromLink, super.key});

  final String? bookingIdFromLink;

  @override
  Widget build(BuildContext context) {
    final attemptState = context.read<PaymentAttemptCubit>().state;
    final attempt = switch (attemptState) {
      AttemptOpened(:final attempt) => attempt,
      AttemptReturned(:final attempt) => attempt,
      _ => null,
    };
    final fromAttempt = attempt?.bookingId;
    final isRemaining =
        attempt?.kind == PaymentKind.remaining && attempt?.paymentId != null;
    final bookingId = AppRoutes.isUuidV4(bookingIdFromLink ?? '')
        ? bookingIdFromLink
        : fromAttempt;
    if (bookingId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go(AppRoutes.bookingsTab('current'));
        }
      });
      return const Scaffold(body: SizedBox.shrink());
    }
    return BlocProvider<PaymentVerificationCubit>(
      key: ValueKey(bookingId),
      create: (context) {
        final cubit = PaymentVerificationCubit(
          bookings: context.read(),
          signals: context.read(),
          bookingId: bookingId,
          logger: context.read<AppLogger>(),
          crashReporter:
              context.read<CrashReporter?>() ?? const NoopCrashReporter(),
          outcomeFor: isRemaining
              ? remainingOutcomeFor(attempt!.paymentId!)
              : null,
          // Test-only shortening; production never binds the override.
          backoff: context.read<PaymentVerificationBackoff?>()?.intervals,
        )..start();
        // The guest has now seen the verification screen: a resume must not
        // pull them here again (US6).
        context.read<PaymentAttemptCubit>().markReturned();
        return cubit;
      },
      child: _ReturnBody(isRemaining: isRemaining),
    );
  }
}

final class _ReturnBody extends StatefulWidget {
  const _ReturnBody({required this.isRemaining});

  final bool isRemaining;

  @override
  State<_ReturnBody> createState() => _ReturnBodyState();
}

final class _ReturnBodyState extends State<_ReturnBody> {
  Countdown? _countdown;
  var _asked = false;

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: BlocSelector<PaymentVerificationCubit, VerifyState, bool>(
          selector: (state) => state is VerifyWaiting,
          builder: (context, waiting) =>
              waiting ? Text(l10n.paymentVerifying) : const SizedBox.shrink(),
        ),
      ),
      body: BlocConsumer<PaymentVerificationCubit, VerifyState>(
        listener: (context, state) {
          if (state is VerifyResolved &&
              (state.outcome == VerificationOutcome.success ||
                  state.outcome == VerificationOutcome.conflict)) {
            // The server decided: the attempt record goes now, so a resume
            // can never reopen this wait. The buttons below only navigate.
            unawaited(context.read<PaymentAttemptCubit>().finish());
          }
          if (state is VerifyResolved &&
              state.outcome == VerificationOutcome.success &&
              !widget.isRemaining &&
              !_asked) {
            _asked = true;
            // US5: the push sheet shows once, after the first successful
            // payment. Tests without a coordinator skip the ask.
            try {
              final coordinator = context.read<PushPermissionCoordinator>();
              unawaited(coordinator.maybeAskAfterFirstSuccess(context));
            } on ProviderNotFoundException {
              // No coordinator in this harness: nothing to ask.
            }
          }
        },
        builder: (context, state) => switch (state) {
          VerifyWaiting() => _Waiting(l10n: l10n),
          VerifyResolved(:final outcome, :final details)
              when !widget.isRemaining =>
            switch (outcome) {
              VerificationOutcome.success => _Success(
                l10n: l10n,
                details: details,
                onCountdown: (countdown) => _countdown = countdown,
              ),
              VerificationOutcome.failed => _Failed(
                l10n: l10n,
                details: details,
              ),
              VerificationOutcome.conflict => _Conflict(
                l10n: l10n,
                details: details,
              ),
              VerificationOutcome.waiting => _Waiting(l10n: l10n),
            },
          VerifyResolved(:final outcome, :final details) => switch (outcome) {
            VerificationOutcome.success => _RemainingSuccess(
              l10n: l10n,
              details: details,
            ),
            VerificationOutcome.failed => _RemainingFailed(
              l10n: l10n,
              details: details,
            ),
            VerificationOutcome.conflict ||
            VerificationOutcome.waiting => _Waiting(l10n: l10n),
          },
          VerifyTimeout() => _Timeout(l10n: l10n),
          // The content only: a second scaffold would add a second app bar.
          VerifyNotAvailable() => EmptyView(
            icon: AppIcons.infoOutline,
            message: l10n.notAvailable,
          ),
        },
      ),
    );
  }
}

final class _Waiting extends StatelessWidget {
  const _Waiting({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final canReopen = context.select<PaymentAttemptCubit, bool>(
      (cubit) => cubit.canReopenPage,
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(Dimens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: l10n.paymentVerifying,
              child: const CircularProgressIndicator(),
            ),
            const SizedBox(height: Dimens.space16),
            Text(l10n.paymentVerifying, textAlign: TextAlign.center),
            const SizedBox(height: Dimens.space8),
            Text(
              l10n.paymentVerifyingBody,
              textAlign: TextAlign.center,
            ),
            if (canReopen) ...[
              const SizedBox(height: Dimens.space24),
              _ReopenCheckoutButton(l10n: l10n),
            ],
          ],
        ),
      ),
    );
  }
}

/// A result that replaces the wait: announced when it appears, without the
/// guest moving to it (specs/008 FR-020).
final class _Outcome extends StatelessWidget {
  const _Outcome({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, textAlign: TextAlign.center),
          const SizedBox(height: Dimens.space8),
          Text(body, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

final class _Success extends StatelessWidget {
  const _Success({
    required this.l10n,
    required this.details,
    required this.onCountdown,
  });

  final AppLocalizations l10n;
  final BookingDetails details;
  final ValueChanged<Countdown?> onCountdown;

  @override
  Widget build(BuildContext context) {
    final attemptCubit = context.read<PaymentAttemptCubit>();
    final deadline = details.ownerResponseDeadline;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(Dimens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.checkCircleOutline, size: 64),
            const SizedBox(height: Dimens.space16),
            _Outcome(
              title: l10n.paymentSuccessTitle,
              body: l10n.paymentSuccessBody,
            ),
            if (deadline != null) ...[
              const SizedBox(height: Dimens.space12),
              _DeadlineCountdown(
                deadlineUtc: deadline,
                onCountdown: onCountdown,
              ),
            ],
            const SizedBox(height: Dimens.space24),
            OnAirPrimaryButton(
              key: const ValueKey('return-view-booking'),
              label: l10n.paymentViewBooking,
              onPressed: () async {
                await attemptCubit.finish();
                if (context.mounted) {
                  context.go(AppRoutes.bookingDetails(details.id));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

final class _RemainingSuccess extends StatelessWidget {
  const _RemainingSuccess({required this.l10n, required this.details});

  final AppLocalizations l10n;
  final BookingDetails details;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(Dimens.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.checkCircleOutline, size: 64),
          const SizedBox(height: Dimens.space16),
          _Outcome(
            title: l10n.remainingPaidTitle,
            body: l10n.remainingPaidBody,
          ),
          const SizedBox(height: Dimens.space24),
          OnAirPrimaryButton(
            key: const ValueKey('return-view-booking'),
            label: l10n.paymentViewBooking,
            onPressed: () async {
              await context.read<PaymentAttemptCubit>().finish();
              if (context.mounted) {
                context.go(AppRoutes.bookingDetails(details.id));
              }
            },
          ),
        ],
      ),
    ),
  );
}

final class _RemainingFailed extends StatelessWidget {
  const _RemainingFailed({required this.l10n, required this.details});

  final AppLocalizations l10n;
  final BookingDetails details;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(Dimens.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.errorOutline, size: 64),
          const SizedBox(height: Dimens.space16),
          _Outcome(
            title: l10n.paymentFailedTitle,
            body: l10n.remainingFailedBody,
          ),
          const SizedBox(height: Dimens.space24),
          OnAirPrimaryButton(
            key: const ValueKey('return-try-again'),
            label: l10n.paymentTryAgain,
            onPressed: () async {
              await context.read<PaymentAttemptCubit>().newAttempt();
              if (context.mounted) {
                context.go(AppRoutes.remainingPayment(details.id));
              }
            },
          ),
        ],
      ),
    ),
  );
}

final class _DeadlineCountdown extends StatefulWidget {
  const _DeadlineCountdown({
    required this.deadlineUtc,
    required this.onCountdown,
  });

  final DateTime deadlineUtc;
  final ValueChanged<Countdown?> onCountdown;

  @override
  State<_DeadlineCountdown> createState() => _DeadlineCountdownState();
}

final class _DeadlineCountdownState extends State<_DeadlineCountdown> {
  late final Countdown _countdown = Countdown(
    deadlineUtc: widget.deadlineUtc,
  );

  /// Announced once (US6/T106): the ticking text must not re-announce every
  /// second, so it sits inside `ExcludeSemantics` and the container carries
  /// a single static deadline label.
  String? _deadlineLabel;

  @override
  void initState() {
    super.initState();
    widget.onCountdown(_countdown);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // One static announcement with the absolute Cairo deadline (FR-038):
    // the ticking text itself is excluded below.
    _deadlineLabel ??= AppLocalizations.of(context).bookingMsgAwaitingOwner(
      formatCairoDayMonthTime(
        widget.deadlineUtc,
        locale: AppLocalizations.of(context).localeName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: _deadlineLabel ?? l10n.paymentVerifying,
      child: ExcludeSemantics(
        child: CountdownText(
          remaining: _countdown.remaining,
          format: (d) => l10n.ownerDeadlineCountdown(Countdown.format(d)),
        ),
      ),
    );
  }
}

final class _Failed extends StatelessWidget {
  const _Failed({required this.l10n, required this.details});

  final AppLocalizations l10n;
  final BookingDetails details;

  @override
  Widget build(BuildContext context) {
    final attemptCubit = context.read<PaymentAttemptCubit>();
    final attemptState = attemptCubit.state;
    // Read the terms before the reset: the new attempt keeps them.
    final termsHash = switch (attemptState) {
      AttemptOpened(:final attempt) => attempt.termsHash,
      AttemptReturned(:final attempt) => attempt.termsHash,
      AttemptFailed(:final attempt) => attempt?.termsHash ?? '',
      _ => '',
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(Dimens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.errorOutline, size: 64),
            const SizedBox(height: Dimens.space16),
            _Outcome(
              title: l10n.paymentFailedTitle,
              body: l10n.paymentFailedBody,
            ),
            const SizedBox(height: Dimens.space24),
            OnAirPrimaryButton(
              key: const ValueKey('return-try-again'),
              label: l10n.paymentTryAgain,
              onPressed: () async {
                await attemptCubit.newAttempt();
                if (!context.mounted) return;
                if (termsHash.isEmpty) {
                  context.go(AppRoutes.property(details.property.id));
                  return;
                }
                final checkIn = details.stay.checkIn;
                final checkOut = details.stay.checkOut;
                context.go(
                  '/book/${details.property.id}/dates'
                  '?checkIn=$checkIn&checkOut=$checkOut'
                  '&guests=${details.guests}'
                  '&terms=${Uri.encodeQueryComponent(termsHash)}'
                  '&restore=stay',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

final class _Conflict extends StatelessWidget {
  const _Conflict({required this.l10n, required this.details});

  final AppLocalizations l10n;
  final BookingDetails details;

  @override
  Widget build(BuildContext context) {
    final attemptCubit = context.read<PaymentAttemptCubit>();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(Dimens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.eventBusy, size: 64),
            const SizedBox(height: Dimens.space16),
            _Outcome(
              title: l10n.paymentConflictTitle,
              body: l10n.paymentConflictBody(
                MoneyFormatter().format(details.paid),
              ),
            ),
            const SizedBox(height: Dimens.space24),
            OnAirPrimaryButton(
              key: const ValueKey('return-find-dates'),
              label: l10n.paymentFindOtherDates,
              onPressed: () async {
                await attemptCubit.finish();
                if (context.mounted) {
                  context.go(AppRoutes.property(details.property.id));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

final class _ReopenCheckoutButton extends StatefulWidget {
  const _ReopenCheckoutButton({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_ReopenCheckoutButton> createState() => _ReopenCheckoutButtonState();
}

final class _ReopenCheckoutButtonState extends State<_ReopenCheckoutButton> {
  var _reopening = false;

  Future<void> _reopen() async {
    if (_reopening) return;
    setState(() => _reopening = true);
    try {
      await context.read<PaymentAttemptCubit>().reopenPage();
      // Keep the action disabled while the external checkout owns the flow.
      // If the guest closes it, reopening the recovery screen creates a new
      // widget and makes the action available again.
    } on Object catch (_) {
      if (mounted) setState(() => _reopening = false);
    }
  }

  @override
  Widget build(BuildContext context) => OnAirPrimaryButton(
    key: const ValueKey('return-reopen-checkout'),
    label: widget.l10n.paymentResumeCheckout,
    isLoading: _reopening,
    onPressed: _reopen,
  );
}

final class _Timeout extends StatelessWidget {
  const _Timeout({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final canReopen = context.select<PaymentAttemptCubit, bool>(
      (cubit) => cubit.canReopenPage,
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(Dimens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.schedule, size: 64),
            const SizedBox(height: Dimens.space16),
            _Outcome(
              title: l10n.paymentTimeoutTitle,
              body: l10n.paymentTimeoutBody,
            ),
            const SizedBox(height: Dimens.space24),
            if (canReopen) ...[
              _ReopenCheckoutButton(l10n: l10n),
              const SizedBox(height: Dimens.space12),
              TextButton(
                key: const ValueKey('return-go-bookings'),
                onPressed: () => context.go(AppRoutes.bookingsTab('current')),
                child: Text(l10n.paymentGoToBookings),
              ),
            ] else
              // The attempt record stays: the booking may still confirm.
              OnAirPrimaryButton(
                key: const ValueKey('return-go-bookings'),
                label: l10n.paymentGoToBookings,
                onPressed: () => context.go(AppRoutes.bookingsTab('current')),
              ),
          ],
        ),
      ),
    );
  }
}
