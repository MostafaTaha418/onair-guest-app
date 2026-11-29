import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/api/generated/fallback/fallback_client.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/network/dio_factory.dart';
import 'package:on_air/core/network/supabase_token_source.dart';
import 'package:on_air/features/booking/data/supabase_booking_flow_repository.dart';
import 'package:on_air/features/booking/domain/booking_flow_repository.dart';
import 'package:on_air/features/bookings/data/supabase_bookings_repository.dart';
import 'package:on_air/features/bookings/domain/bookings_repository.dart';
import 'package:on_air/features/favorites/data/supabase_favorites_repository.dart';
import 'package:on_air/features/listings/data/supabase_listings_repository.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';
import 'package:on_air/features/notifications/data/supabase_notifications_repository.dart';
import 'package:on_air/features/notifications/domain/notifications_repository.dart';
import 'package:on_air/features/reviews/data/supabase_reviews_write_repository.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide ErrorCode;

/// Shared setup for the G6 isolation suites (008 T011–T013). The accounts and
/// their records come from pilot delta P4. A suite signs in as the owner of a
/// record to learn its id, then attacks it as another guest.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const publishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const nodeApiBaseUrl = String.fromEnvironment('NODE_API_BASE_URL');

/// Each account signs in with its phone defines or its email ones.
const guestA = TestAccount(
  phone: String.fromEnvironment('STAGING_TEST_PHONE_A'),
  otp: String.fromEnvironment('STAGING_TEST_OTP_A'),
  email: String.fromEnvironment('STAGING_TEST_EMAIL_A'),
  password: String.fromEnvironment('STAGING_TEST_PASSWORD_A'),
);
const guestB = TestAccount(
  phone: String.fromEnvironment('STAGING_TEST_PHONE_B'),
  otp: String.fromEnvironment('STAGING_TEST_OTP_B'),
  email: String.fromEnvironment('STAGING_TEST_EMAIL_B'),
  password: String.fromEnvironment('STAGING_TEST_PASSWORD_B'),
);
const guestC = TestAccount(
  phone: String.fromEnvironment('STAGING_TEST_PHONE_C'),
  otp: String.fromEnvironment('STAGING_TEST_OTP_C'),
  email: String.fromEnvironment('STAGING_TEST_EMAIL_C'),
  password: String.fromEnvironment('STAGING_TEST_PASSWORD_C'),
);
const seedPropertyId = String.fromEnvironment('SEED_PROPERTY_DEPOSIT_ID');

/// The defines every two-guest suite needs.
Map<String, String> get twoGuestDefines => {
  'SUPABASE_URL': supabaseUrl,
  'SUPABASE_ANON_KEY': publishableKey,
  ...guestA.define('A'),
  ...guestB.define('B'),
};

/// One seeded account and how it signs in.
final class TestAccount {
  const TestAccount({
    required this.phone,
    required this.otp,
    required this.email,
    required this.password,
  });

  final String phone;
  final String otp;
  final String email;
  final String password;

  bool get hasPhone => phone.isNotEmpty && otp.isNotEmpty;
  bool get hasEmail => email.isNotEmpty && password.isNotEmpty;

  /// An entry for [missingDefines]: empty when neither way is configured.
  Map<String, String> define(String letter) => {
    'STAGING_TEST_EMAIL_$letter + PASSWORD_$letter (or PHONE + OTP)':
        hasPhone || hasEmail ? 'set' : '',
  };
}

/// The skip reason naming the empty defines, or null when all are set.
String? missingDefines(Map<String, String> defines) {
  final missing = [
    for (final entry in defines.entries)
      if (entry.value.isEmpty) entry.key,
  ];
  return missing.isEmpty
      ? null
      : 'Skipped: set ${missing.join(', ')} (008 delta P4)';
}

/// One guest on Staging: their own client, session and repositories.
final class StagingGuest {
  StagingGuest._(this.client);

  /// A visitor with no session.
  factory StagingGuest.visitor() =>
      StagingGuest._(SupabaseClient(supabaseUrl, publishableKey));

  static Future<StagingGuest> signIn(TestAccount account) async {
    final guest = StagingGuest.visitor();
    final auth = guest.client.auth;
    if (account.hasPhone) {
      await auth.signInWithOtp(phone: account.phone, shouldCreateUser: false);
      await auth.verifyOTP(
        phone: account.phone,
        token: account.otp,
        type: OtpType.sms,
      );
    } else {
      await auth.signInWithPassword(
        email: account.email,
        password: account.password,
      );
    }
    return guest;
  }

  final SupabaseClient client;

  String get id => client.auth.currentUser!.id;

  Future<dynamic> rpc(String fn, Map<String, dynamic> params) =>
      client.rpc<dynamic>(fn, params: params);

  BookingsRepository get bookings => SupabaseBookingsRepository(rpc: rpc);

  ListingsRepository get listings => SupabaseListingsRepository(rpc: rpc);

  NotificationsRepository get notifications =>
      SupabaseNotificationsRepository(rpc: rpc);

  ReviewsWriteRepository get reviews =>
      SupabaseReviewsWriteRepository(rpc: rpc);

  SupabaseFavoritesRepository get favorites =>
      SupabaseFavoritesRepository(client);

  BookingFlowRepository get flow => SupabaseBookingFlowRepository(
    rpc: rpc,
    node: FallbackClient(
      createNodeDio(
        baseUrl: nodeApiBaseUrl,
        tokens: SupabaseTokenSource(client),
      ),
    ),
  );

  Future<void> close() async {
    if (client.auth.currentSession != null) await client.auth.signOut();
    await client.dispose();
  }
}

/// The rows a direct table read returns. Refusing the whole read counts as
/// seeing nothing; any other error (such as a missing table) still fails.
Future<List<Map<String, dynamic>>> visibleRows(
  Future<List<Map<String, dynamic>>> query,
) async {
  try {
    return await query;
  } on PostgrestException catch (error) {
    if (error.code == rowLevelRefusal) return const [];
    rethrow;
  }
}

/// PostgreSQL `insufficient_privilege`: a grant or RLS policy said no.
const rowLevelRefusal = '42501';

/// A repository call the server refused with one of [codes].
Matcher failsWith(Set<ErrorCode> codes) => throwsA(
  isA<AppFailure>().having(
    (failure) => failure.error.code,
    'code',
    isIn(codes),
  ),
);

/// A hand-sent RPC the server refused with one of [codes].
Matcher raises(Set<String> codes) => throwsA(
  isA<PostgrestException>().having(
    (error) => error.message,
    'message',
    isIn(codes),
  ),
);
