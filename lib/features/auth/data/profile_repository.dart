import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Logs without any account identifier — the raw status value is not PII
/// (review fix 6).
final _log = AppLogger();

final class ProfileRecord {
  const ProfileRecord({
    // A missing payload or field is `unknown`: the server decides, and only
    // an explicit 'incomplete' enters «أكّد رقمك» (review fix 6).
    this.status = AccountStatus.unknown,
    this.isPlatformStaff = false,
    this.authProviders = const {},
    this.hasPassword = true,
    this.hasPasswordKnown = false,
    this.fullName,
    this.phone,
    this.phoneVerified = false,
    this.email,
    this.emailVerified = false,
    this.acceptedTermsVersion,
    this.acceptedTermsAt,
  });

  /// `common_get_my_context` (contracts/supabase-auth.md A4). An
  /// unrecognized status stays `unknown` (forward-compatible).
  factory ProfileRecord.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProfileRecord();
    // Staging originally returned the database profile nested under
    // `profile`; the additive social-auth contract returns the same fields
    // flat. Accept both during the rollout so an older backend does not turn
    // the account card into empty rows.
    final nestedProfile = switch (json['profile']) {
      final Map<dynamic, dynamic> value => Map<String, dynamic>.from(value),
      _ => const <String, dynamic>{},
    };
    final rawStatus =
        json['profile_status'] as String? ?? nestedProfile['status'] as String?;
    final accountStatus = AccountStatus.fromJson(rawStatus);
    if (accountStatus == AccountStatus.unknown && rawStatus != null) {
      _log.warning('profiles.status is not recognized by this build');
    }
    // One account serves the guest and the partner apps; each role has its own
    // state (backend #104). `profiles.status` stays the whole-account state
    // (incomplete / suspended), so a guest role that is suspended or deleted
    // is surfaced here the same way: the tenant app shows its suspended
    // screen while the partner role keeps working.
    final guestStatus = AccountStatus.fromJson(
      json['guest_status'] as String? ??
          nestedProfile['guest_status'] as String?,
    );
    final status =
        accountStatus == AccountStatus.active &&
            (guestStatus == AccountStatus.suspended ||
                guestStatus == AccountStatus.deleted)
        ? guestStatus
        : accountStatus;
    return ProfileRecord(
      status: status,
      isPlatformStaff: _hasActivePlatformMembership(json['workspaces']),
      authProviders:
          ((json['auth_providers'] as List<dynamic>?) ?? const <dynamic>[])
              .whereType<String>()
              .map(AuthProvider.fromJson)
              .whereType<AuthProvider>()
              .toSet(),
      hasPassword: json['has_password'] as bool? ?? true,
      hasPasswordKnown: json.containsKey('has_password'),
      fullName:
          json['full_name'] as String? ?? nestedProfile['full_name'] as String?,
      phone:
          json['phone_e164'] as String? ??
          json['phone'] as String? ??
          nestedProfile['phone_e164'] as String?,
      phoneVerified:
          json['phone_verified'] as bool? ??
          json['phone_confirmed'] as bool? ??
          nestedProfile['phone_verified_at'] != null,
      email: json['email'] as String? ?? nestedProfile['email'] as String?,
      emailVerified:
          json['email_verified'] as bool? ??
          json['email_confirmed'] as bool? ??
          false,
      acceptedTermsVersion:
          json['accepted_terms_version'] as String? ??
          nestedProfile['accepted_terms_version'] as String?,
      acceptedTermsAt:
          (json['accepted_terms_at'] ?? nestedProfile['accepted_terms_at']) ==
              null
          ? null
          : DateTime.parse(
              (json['accepted_terms_at'] ?? nestedProfile['accepted_terms_at'])
                  as String,
            ).toUtc(),
    );
  }

  final AccountStatus status;

  /// An active member of the platform workspace (admin or dashboard staff).
  /// Such accounts cannot use the tenant app (backend #103); the server
  /// refuses every `guest_*` call with `STAFF_ACCOUNT_NOT_ALLOWED`, and this
  /// flag lets the app sign them out right after sign-in.
  final bool isPlatformStaff;
  final Set<AuthProvider> authProviders;
  final bool hasPassword;

  /// Whether the server explicitly supplied [hasPassword]. Older staging
  /// contexts did not, so the auth session supplies the compatibility value.
  final bool hasPasswordKnown;
  final String? fullName;
  final String? phone;
  final bool phoneVerified;
  final String? email;
  final bool emailVerified;
  final String? acceptedTermsVersion;
  final DateTime? acceptedTermsAt;
}

bool _hasActivePlatformMembership(Object? workspaces) =>
    workspaces is List &&
    workspaces.any(
      (item) =>
          item is Map &&
          item['kind'] == 'platform' &&
          item['status'] == 'active',
    );

abstract interface class ProfileSource {
  Future<ProfileRecord> loadOwnProfile(String userId);
}

final class ProfileRepository implements ProfileSource {
  const ProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ProfileRecord> loadOwnProfile(String userId) async {
    // The server-owned context decides completeness, providers and the
    // password flag (A4); the profiles table is no longer read directly.
    final row = await _client.rpc<dynamic>('common_get_my_context');
    return ProfileRecord.fromJson(row as Map<String, dynamic>?);
  }
}
