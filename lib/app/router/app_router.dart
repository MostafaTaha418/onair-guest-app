import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:on_air/app/router/parent_back.dart';
import 'package:on_air/app/router/redirect.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/app/shell/app_shell.dart';
import 'package:on_air/app/splash/splash_screen.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/images/image_variants.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/core/realtime/notification_signal.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/core/time/date_only.dart';
import 'package:on_air/core/time/stay_range.dart';
import 'package:on_air/features/account/domain/account_repository.dart';
import 'package:on_air/features/account/presentation/account_screen.dart';
import 'package:on_air/features/account/presentation/account_suspended_screen.dart';
import 'package:on_air/features/account/presentation/delete/account_deleted_notice.dart';
import 'package:on_air/features/account/presentation/delete/delete_account_cubit.dart';
import 'package:on_air/features/account/presentation/delete/delete_account_screen.dart';
import 'package:on_air/features/account/presentation/notifications/preferences_cubit.dart';
import 'package:on_air/features/account/presentation/notifications/preferences_screen.dart';
import 'package:on_air/features/account/presentation/security/change_password_cubit.dart';
import 'package:on_air/features/account/presentation/security/change_password_screen.dart';
import 'package:on_air/features/account/presentation/security/security_cubit.dart';
import 'package:on_air/features/account/presentation/security/security_screen.dart';
import 'package:on_air/features/app_update/presentation/not_available_screen.dart';
import 'package:on_air/features/app_update/presentation/update_required_screen.dart';
import 'package:on_air/features/auth/domain/auth_repository.dart';
import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/phone_verification/data/mock_phone_verification_repository.dart';
import 'package:on_air/features/auth/phone_verification/domain/phone_verification_repository.dart';
import 'package:on_air/features/auth/phone_verification/presentation/confirm_phone_screen.dart';
import 'package:on_air/features/auth/phone_verification/presentation/phone_verification_cubit.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/auth/presentation/forgot_password_screen.dart';
import 'package:on_air/features/auth/presentation/login_screen.dart';
import 'package:on_air/features/auth/presentation/new_password_screen.dart';
import 'package:on_air/features/auth/presentation/otp_screen.dart';
import 'package:on_air/features/auth/presentation/register_screen.dart';
import 'package:on_air/features/booking/domain/booking_flow_repository.dart';
import 'package:on_air/features/booking/presentation/booking_flow_cubit.dart';
import 'package:on_air/features/booking/presentation/dates_screen.dart';
import 'package:on_air/features/booking/presentation/payment_return_screen.dart';
import 'package:on_air/features/booking/presentation/summary_screen.dart';
import 'package:on_air/features/booking/presentation/verify_identity_cubit.dart';
import 'package:on_air/features/booking/presentation/verify_identity_screen.dart';
import 'package:on_air/features/bookings/data/arrival_instructions_store.dart';
import 'package:on_air/features/bookings/data/bookings_cache.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/domain/booking_status.dart';
import 'package:on_air/features/bookings/domain/bookings_repository.dart';
import 'package:on_air/features/bookings/presentation/booking_details_cubit.dart';
import 'package:on_air/features/bookings/presentation/booking_details_screen.dart';
import 'package:on_air/features/bookings/presentation/bookings_cubit.dart';
import 'package:on_air/features/bookings/presentation/bookings_screen.dart';
import 'package:on_air/features/favorites/presentation/favorites_screen.dart';
import 'package:on_air/features/home/data/home_feed_cache.dart';
import 'package:on_air/features/home/presentation/home_collection_screen.dart';
import 'package:on_air/features/home/presentation/home_cubit.dart';
import 'package:on_air/features/home/presentation/home_screen.dart';
import 'package:on_air/features/listings/data/reference_data_cache.dart';
import 'package:on_air/features/listings/domain/listing_image.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';
import 'package:on_air/features/notifications/domain/notifications_repository.dart';
import 'package:on_air/features/notifications/presentation/notifications_cubit.dart';
import 'package:on_air/features/notifications/presentation/notifications_screen.dart';
import 'package:on_air/features/notifications/presentation/push_permission_coordinator.dart';
import 'package:on_air/features/notifications/presentation/unread_count_cubit.dart';
import 'package:on_air/features/property/domain/resume_intent.dart';
import 'package:on_air/features/property/presentation/gallery_screen.dart';
import 'package:on_air/features/property/presentation/property_cubit.dart';
import 'package:on_air/features/property/presentation/property_navigation.dart';
import 'package:on_air/features/property/presentation/property_screen.dart';
import 'package:on_air/features/property/presentation/reviews_screen.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';
import 'package:on_air/features/reviews/presentation/review_cubit.dart';
import 'package:on_air/features/reviews/presentation/review_screen.dart';
import 'package:on_air/features/search/domain/last_search_store.dart';
import 'package:on_air/features/search/presentation/results_screen.dart';
import 'package:on_air/features/search/presentation/search_cubit.dart';
import 'package:on_air/features/search/presentation/search_screen.dart';
import 'package:on_air/features/stay/data/action_attempt_store.dart';
import 'package:on_air/features/stay/domain/stay_repository.dart';
import 'package:on_air/features/stay/presentation/cancellation/cancellation_cubit.dart';
import 'package:on_air/features/stay/presentation/cancellation/cancellation_screen.dart';
import 'package:on_air/features/stay/presentation/cash/cash_confirm_cubit.dart';
import 'package:on_air/features/stay/presentation/cash/cash_confirm_screen.dart';
import 'package:on_air/features/stay/presentation/cash/cash_receipt_cubit.dart';
import 'package:on_air/features/stay/presentation/cash/cash_receipt_screen.dart';
import 'package:on_air/features/stay/presentation/claims/damage_claim_cubit.dart';
import 'package:on_air/features/stay/presentation/claims/damage_claim_resolver_screen.dart';
import 'package:on_air/features/stay/presentation/claims/damage_claim_screen.dart';
import 'package:on_air/features/stay/presentation/remaining_payment/remaining_payment_cubit.dart';
import 'package:on_air/features/stay/presentation/remaining_payment/remaining_payment_screen.dart';
import 'package:on_air/features/support/data/faq_cache.dart';
import 'package:on_air/features/support/domain/support_repository.dart';
import 'package:on_air/features/support/presentation/case/case_details_cubit.dart';
import 'package:on_air/features/support/presentation/case/case_details_screen.dart';
import 'package:on_air/features/support/presentation/faq/faq_cubit.dart';
import 'package:on_air/features/support/presentation/faq/faq_screen.dart';
import 'package:on_air/features/support/presentation/home/support_home_cubit.dart';
import 'package:on_air/features/support/presentation/home/support_home_screen.dart';
import 'package:on_air/features/support/presentation/new_case/new_case_cubit.dart';
import 'package:on_air/features/support/presentation/new_case/new_case_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

bool _defaultUpdateRequired() => false;

/// Same bounds as `ResumeIntent`'s guests (1–50); anything else means «any».
int? _boundedGuests(String? raw) {
  final value = int.tryParse(raw ?? '');
  return value == null || value < 1 || value > 50 ? null : value;
}

/// A screen that can be opened with nothing under it: back leads to its
/// parent (`AppRoutes.parentOf`).
GoRouterWidgetBuilder _rooted(GoRouterWidgetBuilder builder) =>
    (context, state) => ParentBack(
      parent: AppRoutes.parentOf(state.matchedLocation)!,
      child: builder(context, state),
    );

/// The bookings tab from a `/bookings?tab=` query; anything else is current.
BookingTab _tabFrom(String? raw) => switch (raw) {
  'past' => BookingTab.past,
  'cancelled' => BookingTab.cancelled,
  _ => BookingTab.current,
};

/// The booking flow shares one draft across verify → dates → summary, so
/// the routes live under one shell that owns `BookingFlowCubit`; leaving
/// the branch disposes the draft (contracts/app-routes-g2.md §1).
final _bookingNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'booking',
);

GoRouter createAppRouter({
  required Listenable refreshListenable,
  required AuthCubit authCubit,
  required SearchCubit searchCubit,
  GlobalKey<NavigatorState>? navigatorKey,
  bool Function() updateRequired = _defaultUpdateRequired,
  void Function()? openStore,
}) => GoRouter(
  navigatorKey: navigatorKey,
  initialLocation: AppRoutes.splash,
  refreshListenable: refreshListenable,
  redirect: (_, state) => resolveRedirect(
    RedirectContext(
      location: state.uri.toString(),
      authState: authCubit.state,
      from: state.uri.queryParameters['from'],
      updateRequired: updateRequired(),
    ),
  ),
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      name: 'splash',
      builder: (_, _) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      builder: (_, state) => ParentBack(
        parent: resolveAuthCancelDestination(
          state.uri.queryParameters['cancelTo'],
        ),
        child: const LoginScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.register,
      name: 'register',
      builder: _rooted((_, _) => const RegisterScreen()),
    ),
    GoRoute(
      path: AppRoutes.otp,
      name: 'otp',
      builder: (_, _) => const OtpScreen(),
    ),
    GoRoute(
      path: AppRoutes.completeProfile,
      name: 'complete-profile',
      builder: (context, state) => Builder(
        builder: (builderContext) {
          // The cubit is route-scoped: its flags come from the same account
          // snapshot the screen renders (T047). The locale reads in a real
          // build phase — a route builder can run during the initial route
          // resolution, where an InheritedWidget lookup asserts (review
          // fix 8).
          final locale = AppLocalizations.of(builderContext).localeName;
          final authState = builderContext.read<AuthCubit>().state;
          final account = authState is SignedIn ? authState.account : null;
          final phoneRepository = builderContext
              .read<PhoneVerificationRepository>();
          final clock = phoneRepository is MockPhoneVerificationRepository
              ? phoneRepository.clock
              : null;
          return BlocProvider<PhoneVerificationCubit>(
            create: (context) => PhoneVerificationCubit(
              phoneRepository,
              purpose: PhoneVerificationPurpose.register,
              needsName: account?.fullName == null,
              needsTerms: account?.acceptedTermsVersion == null,
              prefilledName: builderContext.read<AuthCubit>().providerFullName,
              locale: locale,
              currentTermsVersion: null,
              onAlreadyComplete: () =>
                  builderContext.read<AuthCubit>().refreshAccount(),
              clock: clock,
            ),
            child: ConfirmPhoneScreen(
              purpose: PhoneVerificationPurpose.register,
              from: state.uri.queryParameters['from'],
              clock: clock,
            ),
          );
        },
      ),
    ),
    // The change-number screen (S005 US6, T070): an active account only —
    // name and terms are long settled, and the cubit carries no completion
    // callbacks (a success pops with `true`).
    GoRoute(
      path: AppRoutes.accountPhone,
      name: 'account-phone',
      builder: _rooted(
        (context, state) => Builder(
          builder: (builderContext) {
            final locale = AppLocalizations.of(builderContext).localeName;
            final phoneRepository = builderContext
                .read<PhoneVerificationRepository>();
            final clock = phoneRepository is MockPhoneVerificationRepository
                ? phoneRepository.clock
                : null;
            return BlocProvider<PhoneVerificationCubit>(
              create: (context) => PhoneVerificationCubit(
                phoneRepository,
                purpose: PhoneVerificationPurpose.change,
                needsName: false,
                needsTerms: false,
                locale: locale,
                currentTermsVersion: null,
                clock: clock,
              ),
              child: ConfirmPhoneScreen(
                purpose: PhoneVerificationPurpose.change,
                clock: clock,
              ),
            );
          },
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      name: 'forgot-password',
      builder: _rooted((_, _) => const ForgotPasswordScreen()),
    ),
    GoRoute(
      path: AppRoutes.newPassword,
      name: 'new-password',
      builder: _rooted((_, _) => const NewPasswordScreen()),
    ),
    GoRoute(
      path: AppRoutes.notAvailable,
      name: 'not-available',
      builder: _rooted((_, _) => const NotAvailableScreen()),
    ),
    // A suspended/deleted account keeps its session but sees this notice on
    // account-gated routes (review fix 6).
    GoRoute(
      path: AppRoutes.accountSuspended,
      name: 'account-suspended',
      builder: (_, _) => const AccountSuspendedScreen(),
    ),
    GoRoute(
      path: AppRoutes.updateRequired,
      name: 'update-required',
      builder: (_, _) => UpdateRequiredScreen(onOpenStore: openStore),
    ),
    GoRoute(
      path: AppRoutes.propertyPattern,
      name: 'property',
      builder: _rooted((context, state) {
        final id = state.pathParameters['id']!;
        final query = state.uri.queryParameters;
        return BlocProvider<PropertyCubit>(
          create: (context) {
            final cubit = PropertyCubit(
              repo: context.read<ListingsRepository>(),
              connectivity: context.read<ConnectivityCubit>(),
              propertyId: id,
              initialStay: StayRange.tryCreate(
                DateOnly.tryParse(query['checkIn']),
                DateOnly.tryParse(query['checkOut']),
                CairoTime.today(),
              ),
              initialGuests: _boundedGuests(query['guests']),
              pendingResume: ResumeIntent.fromQuery(
                query,
                today: CairoTime.today(),
              ),
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: PropertyScreen(
            propertyId: id,
            // `extra` comes from a listing card's push; never assume the
            // caller's type (a deep link has no extra at all). A bare list is
            // still accepted for older callers.
            heroVariants: switch (state.extra) {
              PropertyHeroArg(:final variants) => variants,
              final List<ImageVariant> variants => variants,
              _ => null,
            },
            heroTag: switch (state.extra) {
              PropertyHeroArg(:final heroTag) => heroTag,
              _ => null,
            },
          ),
        );
      }),
      routes: [
        GoRoute(
          path: 'gallery',
          name: 'property-gallery',
          builder: (context, state) => GalleryScreen(
            propertyId: state.pathParameters['id']!,
            initialIndex:
                int.tryParse(state.uri.queryParameters['index'] ?? '') ?? 0,
            // The details header pushes the images along; a direct link has
            // no extra and the screen falls back to loading them.
            images: state.extra is List<ListingImage>
                ? state.extra! as List<ListingImage>
                : null,
          ),
        ),
        GoRoute(
          path: 'reviews',
          name: 'property-reviews',
          builder: (context, state) =>
              ReviewsScreen(propertyId: state.pathParameters['id']!),
        ),
      ],
    ),
    ShellRoute(
      navigatorKey: _bookingNavigatorKey,
      builder: (context, state, child) {
        final propertyId = state.pathParameters['propertyId']!;
        final query = state.uri.queryParameters;
        // The flow's steps share this one route on the root navigator.
        return ParentBack(
          parent: AppRoutes.property(propertyId),
          child: BlocProvider<BookingFlowCubit>(
            key: ValueKey(propertyId),
            create: (context) {
              final cubit = BookingFlowCubit(
                listings: context.read<ListingsRepository>(),
                flow: context.read<BookingFlowRepository>(),
                connectivity: context.read<ConnectivityCubit>(),
                propertyId: propertyId,
                termsHash: query['terms'] ?? '',
                // The dates screen starts with an empty calendar from search
                // or the details page — the stay is picked there with two
                // explicit taps. The carried dates only return from a payment
                // retry, which restores the guest's picked stay.
                initialStay: query['restore'] == 'stay'
                    ? StayRange.tryCreate(
                        DateOnly.tryParse(query['checkIn']),
                        DateOnly.tryParse(query['checkOut']),
                        CairoTime.today(),
                      )
                    : null,
                initialGuests: _boundedGuests(query['guests']),
              );
              unawaited(cubit.load());
              return cubit;
            },
            child: child,
          ),
        );
      },
      routes: [
        GoRoute(
          path: AppRoutes.bookingEntryPattern,
          name: 'booking-dates',
          builder: (_, state) =>
              DatesScreen(propertyId: state.pathParameters['propertyId']!),
        ),
        GoRoute(
          path: AppRoutes.bookingSummaryPattern,
          name: 'booking-summary',
          builder: (_, state) =>
              SummaryScreen(propertyId: state.pathParameters['propertyId']!),
        ),
        GoRoute(
          path: AppRoutes.bookingVerifyPattern,
          name: 'booking-verify',
          builder: (context, state) => BlocProvider<VerifyIdentityCubit>(
            create: (context) {
              final cubit = VerifyIdentityCubit(
                flow: context.read<BookingFlowRepository>(),
                auth: context.read<AuthRepository>(),
              );
              unawaited(cubit.start());
              return cubit;
            },
            child: const VerifyIdentityScreen(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.support,
      name: 'support',
      builder: _rooted(
        (context, _) => BlocProvider<SupportHomeCubit>(
          create: (context) {
            final cubit = SupportHomeCubit(
              repository: context.read<SupportRepository>(),
              signals: context.read<NotificationSignalSource>(),
              connection: context.read<ConnectivityCubit>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: const SupportHomeScreen(),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.supportFaq,
      name: 'support-faq',
      builder: _rooted(
        (context, _) => BlocProvider<FaqCubit>(
          create: (context) {
            final cubit = FaqCubit(
              repository: context.read<SupportRepository>(),
              cache: context.read<FaqCache>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: const FaqScreen(),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.supportNew,
      name: 'support-new',
      builder: _rooted((_, state) {
        String? validUuid(String? value) =>
            value != null && AppRoutes.isUuidV4(value) ? value : null;
        return BlocProvider<NewCaseCubit>(
          create: (context) =>
              NewCaseCubit(
                repository: context.read<SupportRepository>(),
                bookings: context.read<BookingsRepository>(),
                resolvePropertyTitle: (propertyId) async =>
                    (await context.read<ListingsRepository>().property(
                      propertyId,
                    )).title,
                connection: context.read<ConnectivityCubit>(),
              )..open(
                bookingId: validUuid(state.uri.queryParameters['booking']),
                propertyId: validUuid(state.uri.queryParameters['property']),
                type: state.uri.queryParameters['type'],
              ),
          child: const NewCaseScreen(),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.accountSecurity,
      name: 'account-security',
      builder: _rooted(
        (context, _) => BlocProvider<SecurityCubit>(
          create: (context) {
            final cubit = SecurityCubit(context.read<AccountRepository>());
            unawaited(cubit.load());
            return cubit;
          },
          child: const SecurityScreen(),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.accountPassword,
      name: 'account-password',
      redirect: (_, _) {
        final state = authCubit.state;
        return state is SignedIn && !state.account.hasPassword
            ? AppRoutes.accountSecurity
            : null;
      },
      builder: _rooted(
        (context, _) => BlocProvider<ChangePasswordCubit>(
          create: (context) => ChangePasswordCubit(
            context.read<AccountRepository>(),
          ),
          child: const ChangePasswordScreen(),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.accountNotifications,
      name: 'account-notifications',
      builder: _rooted(
        (context, _) => BlocProvider<PreferencesCubit>(
          create: (context) {
            final cubit = PreferencesCubit(
              context.read<AccountRepository>(),
              deviceNotificationsBlocked: context
                  .read<PushPermissionCoordinator>()
                  .shouldShowOffNotice,
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: const PreferencesScreen(),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.accountDelete,
      name: 'account-delete',
      builder: _rooted(
        (context, _) => BlocProvider<DeleteAccountCubit>(
          create: (context) => DeleteAccountCubit(
            repository: context.read<AccountRepository>(),
            auth: context.read<AuthCubit>(),
          ),
          child: const DeleteAccountScreen(),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.bookingDetailsPattern,
      name: 'booking-details',
      builder: _rooted((context, state) {
        final bookingId = state.pathParameters['id']!;
        return BlocProvider<BookingDetailsCubit>(
          create: (context) {
            final cubit = BookingDetailsCubit(
              bookings: context.read<BookingsRepository>(),
              cache: context.read<BookingsCache>(),
              arrival: context.read<ArrivalInstructionsStore>(),
              signals: context.read<NotificationSignalSource>(),
              connectivity: context.read<ConnectivityCubit>(),
              bookingId: bookingId,
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: BookingDetailsScreen(
            bookingId: bookingId,
            focus: switch (state.uri.queryParameters['focus']) {
              'offer' => 'offer',
              'claims' => 'claims',
              'payments' => 'payments',
              _ => null,
            },
          ),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.remainingPaymentPattern,
      name: 'linked-remaining-payment',
      builder: _rooted((context, state) {
        final bookingId = state.pathParameters['id']!;
        return BlocProvider<RemainingPaymentCubit>(
          create: (context) {
            final cubit = RemainingPaymentCubit(
              bookings: context.read<BookingsRepository>(),
              registry: context.read(),
              connectivity: context.read<ConnectivityCubit>(),
              bookingId: bookingId,
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: RemainingPaymentScreen(bookingId: bookingId),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.damageClaimPattern,
      name: 'linked-damage-claim',
      builder: _rooted((context, state) {
        final bookingId = state.pathParameters['id']!;
        final claimId = state.pathParameters['claimId']!;
        return BlocProvider<DamageClaimCubit>(
          create: (context) {
            final cubit = DamageClaimCubit(
              stay: context.read<StayRepository>(),
              bookings: context.read<BookingsRepository>(),
              attempts: context.read<ActionAttemptStore>(),
              registry: context.read<BookingActionRegistry>(),
              connectivity: context.read<ConnectivityCubit>(),
              logger: context.read<AppLogger>(),
              bookingId: bookingId,
              claimId: claimId,
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: DamageClaimScreen(bookingId: bookingId, claimId: claimId),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.cashConfirmPattern,
      name: 'cash-confirm',
      builder: _rooted((context, state) {
        final bookingId = state.pathParameters['id']!;
        return BlocProvider<CashConfirmCubit>(
          create: (context) {
            final cubit = CashConfirmCubit(
              bookings: context.read<BookingsRepository>(),
              stay: context.read<StayRepository>(),
              attempts: context.read<ActionAttemptStore>(),
              registry: context.read<BookingActionRegistry>(),
              connectivity: context.read<ConnectivityCubit>(),
              logger: context.read<AppLogger>(),
              bookingId: bookingId,
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: CashConfirmScreen(bookingId: bookingId),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.receiptPattern,
      name: 'cash-receipt',
      builder: _rooted((context, state) {
        final bookingId = state.pathParameters['id']!;
        final paymentId = state.pathParameters['paymentId']!;
        return BlocProvider<CashReceiptCubit>(
          create: (context) {
            final cubit = CashReceiptCubit(
              bookings: context.read<BookingsRepository>(),
              cache: context.read<BookingsCache>(),
              connectivity: context.read<ConnectivityCubit>(),
              bookingId: bookingId,
              paymentId: paymentId,
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: CashReceiptScreen(bookingId: bookingId, paymentId: paymentId),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.cancelBookingPattern,
      name: 'cancel-booking',
      builder: _rooted((context, state) {
        final bookingId = state.pathParameters['id']!;
        return BlocProvider<CancellationCubit>(
          create: (context) {
            final cubit = CancellationCubit(
              crashReporter:
                  context.read<CrashReporter?>() ?? const NoopCrashReporter(),
              stay: context.read<StayRepository>(),
              attempts: context.read<ActionAttemptStore>(),
              connectivity: context.read<ConnectivityCubit>(),
              logger: context.read<AppLogger>(),
              bookingId: bookingId,
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: CancellationScreen(bookingId: bookingId),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.damageClaimResolverPattern,
      name: 'damage-claim-resolver',
      builder: _rooted(
        (_, state) => DamageClaimResolverScreen(
          claimId: state.pathParameters['claimId']!,
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.bookingReviewPattern,
      name: 'linked-booking-review',
      builder: _rooted((context, state) {
        final bookingId = state.pathParameters['id'] ?? '';
        if (!AppRoutes.isUuidV4(bookingId)) return const NotAvailableScreen();
        return BlocProvider<ReviewCubit>(
          create: (context) => ReviewCubit(
            reviews: context.read<ReviewsWriteRepository>(),
            bookingId: bookingId,
          ),
          child: ReviewScreen(bookingId: bookingId),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.supportCasePattern,
      name: 'linked-support-case',
      builder: _rooted((context, state) {
        final caseId = state.pathParameters['caseId'] ?? '';
        if (!AppRoutes.isUuidV4(caseId)) return const NotAvailableScreen();
        return BlocProvider<CaseDetailsCubit>(
          create: (context) {
            final cubit = CaseDetailsCubit(
              caseId: caseId,
              repository: context.read<SupportRepository>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
          child: CaseDetailsScreen(caseId: caseId),
        );
      }),
    ),
    GoRoute(
      path: AppRoutes.paymentReturnPath,
      name: 'payment-return',
      builder: _rooted(
        (_, state) => PaymentReturnScreen(
          bookingIdFromLink: state.uri.queryParameters['booking'],
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.favorites,
      name: 'favorites',
      builder: _rooted((_, _) => const FavoritesScreen()),
    ),
    GoRoute(
      path: AppRoutes.filterResults,
      name: 'filter-results',
      builder: _rooted(
        (context, state) => BlocProvider<SearchCubit>(
          create: (context) => SearchCubit(
            repo: context.read<ListingsRepository>(),
            lastSearch: context.read<LastSearchStore>(),
            connectivity: context.read<ConnectivityCubit>(),
            rememberLastSearch: false,
          ),
          child: _ResultsQueryOpener(
            query: state.uri.queryParameters,
            filterMode: true,
          ),
        ),
      ),
    ),
    // One area's listings, opened from Home. A top-level route (above the
    // shell) with its own SearchCubit, so Back returns to Home instead of
    // landing on the Search tab (contracts/app-routes-g2.md §2).
    GoRoute(
      path: AppRoutes.areaResults,
      name: 'area-results',
      builder: _rooted(
        (context, state) => BlocProvider<SearchCubit>(
          create: (context) => SearchCubit(
            repo: context.read<ListingsRepository>(),
            lastSearch: context.read<LastSearchStore>(),
            connectivity: context.read<ConnectivityCubit>(),
            rememberLastSearch: false,
          ),
          child: _ResultsQueryOpener(query: state.uri.queryParameters),
        ),
      ),
    ),
    for (final collection in HomeCollection.values)
      GoRoute(
        path: switch (collection) {
          HomeCollection.areas => AppRoutes.homeAreas,
          HomeCollection.today => AppRoutes.homeToday,
          HomeCollection.newest => AppRoutes.homeNewest,
        },
        builder: _rooted(
          (_, _) => HomeCollectionScreen(collection: collection),
        ),
      ),
    StatefulShellRoute.indexedStack(
      builder: (context, _, shell) => BlocProvider<SearchCubit>.value(
        value: searchCubit,
        child: AppShell(navigationShell: shell),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              name: 'home',
              builder: (context, state) => BlocProvider<HomeCubit>(
                create: (context) {
                  final cubit = HomeCubit(
                    repo: context.read<ListingsRepository>(),
                    cache: context.read<HomeFeedCache>(),
                    reference: context.read<ReferenceDataCache>(),
                    connectivity: context.read<ConnectivityCubit>(),
                    auth: context.read<AuthCubit>(),
                  );
                  unawaited(cubit.start());
                  return cubit;
                },
                // After a deletion the navigation lands here with a one-shot
                // extra; the screen renders «حسابك اتحذف» once (T070).
                child: HomeScreen(
                  deletedNotice: state.extra is AccountDeletedNotice,
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.search,
              name: 'search',
              builder: (_, _) => const SearchScreen(),
              routes: [
                GoRoute(
                  path: 'results',
                  name: 'search-results',
                  builder: (_, state) =>
                      _ResultsQueryOpener(query: state.uri.queryParameters),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.bookings,
              name: 'bookings',
              builder: (context, state) {
                final tab = _tabFrom(state.uri.queryParameters['tab']);
                return BlocProvider<BookingsCubit>(
                  create: (context) {
                    final cubit = BookingsCubit(
                      bookings: context.read<BookingsRepository>(),
                      cache: context.read<BookingsCache>(),
                      connectivity: context.read<ConnectivityCubit>(),
                    );
                    unawaited(cubit.start(tab));
                    return cubit;
                  },
                  child: BookingsScreen(initialTab: tab),
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.notifications,
              name: 'notifications',
              builder: (context, _) => BlocProvider<NotificationsCubit>(
                create: (context) {
                  final cubit = NotificationsCubit(
                    notifications: context.read<NotificationsRepository>(),
                    signals: context.read<NotificationSignalSource>(),
                    connectivity: context.read<ConnectivityCubit>(),
                    unread: context.read<UnreadCountCubit>(),
                  );
                  unawaited(cubit.load());
                  return cubit;
                },
                child: const NotificationsScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.account,
              name: 'account',
              builder: (_, _) => const AccountScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Opens the results query for every new location. Repeat queries are
/// deduplicated inside `SearchCubit.openFromQuery` itself (research R9).
final class _ResultsQueryOpener extends StatefulWidget {
  const _ResultsQueryOpener({required this.query, this.filterMode = false});

  final Map<String, String> query;
  final bool filterMode;

  @override
  State<_ResultsQueryOpener> createState() => _ResultsQueryOpenerState();
}

final class _ResultsQueryOpenerState extends State<_ResultsQueryOpener> {
  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void didUpdateWidget(_ResultsQueryOpener oldWidget) {
    super.didUpdateWidget(oldWidget);
    _open();
  }

  void _open() {
    unawaited(context.read<SearchCubit>().openFromQuery(widget.query));
  }

  @override
  Widget build(BuildContext context) =>
      ResultsScreen(filterMode: widget.filterMode);
}
