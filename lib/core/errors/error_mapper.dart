import 'package:on_air/core/auth/profile_gate.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/unexpected_api_error.dart';
import 'package:on_air/core/logging/crash_reporter.dart';

abstract final class ErrorMapper {
  /// Where unexpected errors are reported; bootstrap sets it. Expected domain
  /// codes are never reported (contracts/crash-reporting.md).
  static CrashReporter reporter = const NoopCrashReporter();

  static const _keys = <String, (ErrorCode, String)>{
    'UNAUTHENTICATED': (ErrorCode.unauthenticated, 'errorUnauthenticated'),
    'PHONE_COUNTRY_NOT_SUPPORTED': (
      ErrorCode.phoneCountryNotSupported,
      'authPhoneCountryNotSupported',
    ),
    'OTP_INVALID': (ErrorCode.otpInvalid, 'authOtpInvalid'),
    'OTP_EXPIRED': (ErrorCode.otpExpired, 'authOtpExpired'),
    'RATE_LIMITED': (ErrorCode.rateLimited, 'authRateLimited'),
    'VALIDATION_FAILED': (ErrorCode.validationFailed, 'errorValidationFailed'),
    'TERMS_CHANGED': (ErrorCode.termsChanged, 'authTermsChanged'),
    'PROFILE_INCOMPLETE': (
      ErrorCode.profileIncomplete,
      'authProfileIncomplete',
    ),
    'APP_VERSION_UNSUPPORTED': (
      ErrorCode.appVersionUnsupported,
      'appUpdateRequired',
    ),
    'PHONE_NOT_VERIFIED': (
      ErrorCode.phoneNotVerified,
      'bookingPhoneNotVerified',
    ),
    'EMAIL_NOT_VERIFIED': (
      ErrorCode.emailNotVerified,
      'bookingEmailNotVerified',
    ),
    'DATES_UNAVAILABLE': (
      ErrorCode.datesUnavailable,
      'bookingDatesUnavailable',
    ),
    'GUESTS_EXCEEDED': (ErrorCode.guestsExceeded, 'bookingGuestsExceeded'),
    'QUOTE_EXPIRED': (ErrorCode.quoteExpired, 'bookingQuoteExpired'),
    'NOT_FOUND': (ErrorCode.notFound, 'propertyNotAvailable'),
    'PROPERTY_NOT_AVAILABLE': (
      ErrorCode.propertyNotAvailable,
      'propertyNotAvailable',
    ),
    'ACTION_NOT_ALLOWED': (ErrorCode.actionNotAllowed, 'errorActionNotAllowed'),
    'COLLECTOR_NOT_AUTHORIZED': (
      ErrorCode.collectorNotAuthorized,
      'stayCollectorNotAuthorized',
    ),
    'ACCOUNT_SUSPENDED': (ErrorCode.accountSuspended, 'errorAccountSuspended'),
    'PHONE_ALREADY_USED': (ErrorCode.phoneAlreadyUsed, 'authPhoneAlreadyUsed'),
    'POLICY_OUT_OF_BOUNDS': (
      ErrorCode.policyOutOfBounds,
      'bookingPolicyOutOfBounds',
    ),
    'CONFLICT': (ErrorCode.conflict, 'errorConflict'),
    'INVALID_BOOKING_STATE': (
      ErrorCode.invalidBookingState,
      'bookingStateChanged',
    ),
    'DUPLICATE_OPERATION': (
      ErrorCode.duplicateOperation,
      'errorDuplicateOperation',
    ),
    'PAYMENT_AMOUNT_MISMATCH': (
      ErrorCode.paymentAmountMismatch,
      'paymentVerificationIssue',
    ),
    'CANCELLATION_TERMS_CHANGED': (
      ErrorCode.cancellationTermsChanged,
      'cancellationTermsChanged',
    ),
    'REMAINING_NOT_PAID': (
      ErrorCode.remainingNotPaid,
      'stayRemainingNotPaid',
    ),
    'CASH_NOT_ALLOWED': (ErrorCode.cashNotAllowed, 'stayCashNotAllowed'),
    'CASH_AMOUNT_CHANGED': (
      ErrorCode.cashAmountChanged,
      'stayCashAmountChanged',
    ),
    'CLAIM_ALREADY_ANSWERED': (
      ErrorCode.claimAlreadyAnswered,
      'claimAlreadyAnswered',
    ),
    'OFFER_NOT_AVAILABLE': (
      ErrorCode.offerNotAvailable,
      'offerNotAvailable',
    ),
    'PROFILE_ALREADY_COMPLETE': (
      ErrorCode.profileAlreadyComplete,
      'authProfileIncomplete',
    ),
    'OTP_SEND_BLOCKED': (ErrorCode.otpSendBlocked, 'otpBlockedUntil'),
    'PHONE_NOT_ON_WHATSAPP': (
      ErrorCode.phoneNotOnWhatsApp,
      'whatsappNotOnWhatsApp',
    ),
    'APP_ATTESTATION_FAILED': (
      ErrorCode.appAttestationFailed,
      'otpAttestationFailed',
    ),
    'OTP_TEMPORARILY_UNAVAILABLE': (
      ErrorCode.otpTemporarilyUnavailable,
      'otpTemporarilyUnavailable',
    ),
    'OTP_SUPERSEDED': (ErrorCode.otpSuperseded, 'whatsappUseLatestCode'),
    'OTP_ATTEMPTS_EXCEEDED': (
      ErrorCode.otpAttemptsExceeded,
      'otpAttemptsExceeded',
    ),
    'CASE_CLOSED': (ErrorCode.caseClosed, 'supportCaseClosed'),
    'ATTACHMENT_REJECTED': (
      ErrorCode.attachmentRejected,
      'supportAttachmentRejectedType',
    ),
    'SESSION_REVOKED': (ErrorCode.sessionRevoked, 'errorUnauthenticated'),
    'SESSION_IS_CURRENT': (
      ErrorCode.sessionIsCurrent,
      'accountSessionIsCurrent',
    ),
    'PASSWORD_INCORRECT': (
      ErrorCode.passwordIncorrect,
      'accountPasswordIncorrect',
    ),
    'PASSWORD_WEAK': (ErrorCode.passwordWeak, 'authPasswordRule'),
    'ACCOUNT_HAS_ACTIVE_BOOKINGS': (
      ErrorCode.accountHasActiveBookings,
      'accountHasActiveBookings',
    ),
    'STAFF_ACCOUNT_NOT_ALLOWED': (
      ErrorCode.staffAccountNotAllowed,
      'authStaffAccountNotAllowed',
    ),
    'CANNOT_BOOK_OWN_PROPERTY': (
      ErrorCode.cannotBookOwnProperty,
      'errorCannotBookOwnProperty',
    ),
    'CHECKOUT_NOT_CONFIRMED': (
      ErrorCode.checkoutNotConfirmed,
      'reviewCheckoutNotConfirmed',
    ),
    'ALREADY_REVIEWED': (ErrorCode.alreadyReviewed, 'reviewAlreadySubmitted'),
    'COMMENT_TOO_LONG': (ErrorCode.commentTooLong, 'reviewCommentTooLong'),
    'COMMENT_TOO_SHORT': (ErrorCode.commentTooShort, 'reviewCommentTooShort'),
    'INTERNAL': (ErrorCode.internal, 'errorUnexpected'),
  };

  static ApiError fromCode(
    String code, {
    String? requestId,
    Map<String, dynamic>? details,
    String? retryAfterHeader,
  }) {
    final mapping = _keys[code] ?? _keys['INTERNAL']!;
    final seconds =
        _retrySeconds(details?['retry_after_seconds']) ??
        _retrySeconds(retryAfterHeader);
    // The server is the gate's authority: these two codes mean the session's
    // account state changed, so AuthCubit re-reads it and the router can
    // redirect (research R9).
    // `ACCOUNT_SUSPENDED` also means the account state changed: since backend
    // #104 a role can be suspended on its own, and the router must reach the
    // suspended screen without a restart.
    if (mapping.$1 == ErrorCode.profileIncomplete ||
        mapping.$1 == ErrorCode.phoneNotVerified ||
        mapping.$1 == ErrorCode.accountSuspended) {
      ProfileGate.notify();
    }
    // Platform staff cannot use this app: any `guest_*` call that says so ends
    // the session through AuthCubit (backend #103).
    if (mapping.$1 == ErrorCode.staffAccountNotAllowed) {
      ProfileGate.notifyStaff();
    }
    if (mapping.$1 == ErrorCode.internal) {
      reporter.record(
        UnexpectedApiError(code: code, requestId: requestId),
        StackTrace.current,
      );
    }
    final messageKey = code == 'ATTACHMENT_REJECTED'
        ? switch (details?['reason']) {
            'too_large' => 'supportAttachmentRejectedTooLarge',
            'too_many' => 'supportAttachmentRejectedTooMany',
            _ => 'supportAttachmentRejectedType',
          }
        : mapping.$2;
    return ApiError(
      code: mapping.$1,
      messageKey: messageKey,
      requestId: requestId,
      details: details,
      retryAfter: seconds == null ? null : Duration(seconds: seconds),
    );
  }

  static ApiError noResponse() => const ApiError(
    code: ErrorCode.network,
    messageKey: 'errorNoConnection',
  );

  /// Whether [code] has a mapping. Supabase raises every error as `P0001`
  /// with the real code in the message, so callers check before mapping.
  static bool hasCode(String code) => _keys.containsKey(code);

  static int? _retrySeconds(Object? value) {
    final parsed = int.tryParse('$value');
    return parsed == null || parsed < 0 ? null : parsed;
  }
}
