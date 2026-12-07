import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/domain/social_identity.dart';

final class AuthRateLimited implements Exception {
  const AuthRateLimited(this.until);

  /// Server-provided UTC deadline.
  final DateTime until;
}

final class AuthCodeRejected implements Exception {
  const AuthCodeRejected(this.code);
  final String code;
}

final class AuthRequestRejected implements Exception {
  const AuthRequestRejected(this.code);
  final String code;
}

final class ProfileTermsChanged implements Exception {
  const ProfileTermsChanged();
}

/// Correct email + password, but the email is not confirmed yet. A new
/// verification code was requested; the guest continues on the code screen.
final class AuthVerificationRequired implements Exception {
  const AuthVerificationRequired(this.challenge);
  final CodeChallenge challenge;
}

/// The account belongs to the platform staff (admin or dashboard), which the
/// tenant app refuses (`STAFF_ACCOUNT_NOT_ALLOWED`, backend #103). The caller
/// ends the session; no account is ever returned.
final class AuthStaffAccountNotAllowed implements Exception {
  const AuthStaffAccountNotAllowed();
}

/// The auth server could not be reached (no connection, timeout). Never
/// mapped to "wrong code" or "wrong password".
final class AuthNetworkFailure implements Exception {
  const AuthNetworkFailure();
}

abstract interface class AuthRepository {
  Stream<GuestAccount?> get authStateChanges;

  Future<GuestAccount?> restoreSession();

  /// Native Google sign-in: the sheet produces an ID token that the server
  /// exchanges for a session. Cancelled sheets throw
  /// [SocialSignInCancelled] and never reach the UI as an error.
  Future<SocialSignInResult> signInWithGoogle();

  /// Native Apple sign-in (iOS only); off-platform this throws
  /// [SocialSignInUnavailable].
  Future<SocialSignInResult> signInWithApple();

  /// Re-reads the server context for the current session. Completeness,
  /// providers and the password flag come from the server (S005), so the
  /// router reacts to `PROFILE_INCOMPLETE` / `PHONE_NOT_VERIFIED` by calling
  /// this (research R9).
  Future<GuestAccount?> refreshAccount();
  Future<CodeChallenge> signUpEmail(
    String name,
    String email,
    String password,
    String termsVersion, {
    String locale = 'ar',
  });
  Future<CodeChallenge> requestEmailVerification(String email);
  Future<GuestAccount> verifyEmailCode(String email, String code);
  Future<GuestAccount> signInEmail(String email, String password);
  Future<CodeChallenge> requestRecovery(String email);
  Future<void> verifyRecovery(String email, String code);
  Future<GuestAccount> setNewPassword(String password);
  Future<void> signOut();
}
