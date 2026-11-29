import 'dart:async';

import 'package:on_air/features/auth/domain/auth_repository.dart';
import 'package:on_air/features/auth/domain/auth_state.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/domain/social_identity.dart';

final class FakeAuthRepository implements AuthRepository {
  final _changes = StreamController<GuestAccount?>.broadcast();
  GuestAccount? account;
  CodeChallenge? challenge;
  AuthRateLimited? rateLimit;
  Exception? requestRecoveryError;
  Exception? verifyEmailError;
  Exception? signInEmailError;
  SocialSignInResult? socialResult;
  Exception? socialError;
  int socialSignInCalls = 0;
  Future<void>? requestEmailVerificationBarrier;
  Future<void>? signUpEmailBarrier;
  Future<void>? requestRecoveryBarrier;
  Future<void>? setNewPasswordBarrier;
  int requestEmailVerificationCalls = 0;
  int signUpEmailCalls = 0;
  int requestRecoveryCalls = 0;
  int setNewPasswordCalls = 0;
  int refreshAccountCalls = 0;
  String? lastEmail;
  String? lastPassword;
  String? lastName;
  String? lastTermsVersion;
  String? lastLocale;
  String? lastRecoveryEmail;

  @override
  Stream<GuestAccount?> get authStateChanges => _changes.stream;
  void publish(GuestAccount? value) {
    account = value;
    _changes.add(value);
  }

  Future<void> dispose() => _changes.close();

  /// Holds the session restore, like a slow keystore and network.
  Future<void>? restoreBarrier;

  @override
  Future<GuestAccount?> restoreSession() async {
    await restoreBarrier;
    return account;
  }

  @override
  Future<GuestAccount?> refreshAccount() async {
    refreshAccountCalls += 1;
    return account;
  }

  Future<SocialSignInResult> _social() async {
    socialSignInCalls += 1;
    if (socialError case final error?) throw error;
    return socialResult ?? SocialSignInResult(account: account!);
  }

  @override
  Future<SocialSignInResult> signInWithGoogle() => _social();

  @override
  Future<SocialSignInResult> signInWithApple() => _social();

  @override
  Future<CodeChallenge> signUpEmail(
    String name,
    String email,
    String password,
    String termsVersion, {
    String locale = 'ar',
  }) async {
    signUpEmailCalls += 1;
    await signUpEmailBarrier;
    lastName = name;
    lastTermsVersion = termsVersion;
    lastLocale = locale;
    lastEmail = email;
    lastPassword = password;
    return challenge ??
        CodeChallenge(
          channel: VerificationChannel.emailSignup,
          target: email,
          resendAt: DateTime.utc(2026),
        );
  }

  @override
  Future<CodeChallenge> requestEmailVerification(String email) async {
    requestEmailVerificationCalls += 1;
    await requestEmailVerificationBarrier;
    lastEmail = email;
    if (rateLimit case final limit?) throw limit;
    return challenge ??
        CodeChallenge(
          channel: VerificationChannel.emailSignup,
          target: email,
          resendAt: DateTime.utc(2026),
        );
  }

  @override
  Future<GuestAccount> verifyEmailCode(String email, String code) async {
    if (verifyEmailError case final error?) throw error;
    return account!;
  }

  @override
  Future<GuestAccount> signInEmail(String email, String password) async {
    lastEmail = email;
    lastPassword = password;
    if (signInEmailError case final error?) throw error;
    return account!;
  }

  @override
  Future<CodeChallenge> requestRecovery(String email) async {
    requestRecoveryCalls += 1;
    await requestRecoveryBarrier;
    lastRecoveryEmail = email;
    if (requestRecoveryError case final error?) throw error;
    return challenge ??
        CodeChallenge(
          channel: VerificationChannel.emailRecovery,
          target: email,
          resendAt: DateTime.utc(2026),
        );
  }

  @override
  Future<void> verifyRecovery(String email, String code) async {}
  @override
  Future<GuestAccount> setNewPassword(String password) async {
    setNewPasswordCalls += 1;
    await setNewPasswordBarrier;
    return account!;
  }

  @override
  Future<void> signOut() async {
    publish(null);
  }
}
