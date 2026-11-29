import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'helpers/isolation.dart';

/// 008 T013: an account with no confirmed phone is refused every account
/// action even when the request is sent by hand, but can still sign out and
/// ask to delete the account (FR-005). Guest C must be `incomplete`; sign in
/// with the phone defines or the email ones.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const hasPhone = phoneC != '' && otpC != '';
  const hasEmail = emailC != '' && passwordC != '';

  group(
    'incomplete account',
    () {
      late StagingGuest c;

      setUpAll(() async {
        c = hasPhone
            ? await StagingGuest.withPhone(phoneC, otpC)
            : await StagingGuest.withPassword(emailC, passwordC);
        final context = Map<String, dynamic>.from(
          await c.rpc('common_get_my_context', {}) as Map,
        );
        expect(
          context['profile_status'],
          'incomplete',
          reason: 'P4 seed: guest C must be incomplete',
        );
      });

      tearDownAll(() => c.close());

      const refused = {'PROFILE_INCOMPLETE'};

      test('cannot quote a stay', () async {
        final property = await c.listings.property(seedPropertyId);
        final from = DateTime.now().toUtc().add(const Duration(days: 90));
        String day(DateTime date) => date.toIso8601String().substring(0, 10);

        await expectLater(
          c.rpc('guest_quote_booking', {
            'p_property_id': seedPropertyId,
            'p_check_in': day(from),
            'p_check_out': day(from.add(const Duration(days: 2))),
            'p_guests': 1,
            'p_terms_hash': property.termsVersion,
          }),
          raises(refused),
        );
      });

      test('cannot start a booking', () async {
        await expectLater(
          c.rpc('guest_start_booking', {
            'p_quote_id': const Uuid().v4(),
            'p_terms_hash': 'isolation-suite',
            'p_idempotency_key': const Uuid().v4(),
          }),
          raises(refused),
        );
      });

      test('cannot add a favorite', () async {
        await expectLater(
          c.favorites.add(c.id, seedPropertyId),
          throwsA(
            isA<PostgrestException>().having(
              (error) => error.code,
              'code',
              rowLevelRefusal,
            ),
          ),
        );
        expect(await c.favorites.listPropertyIds(c.id), isEmpty);
      });

      test('cannot submit a review', () async {
        await expectLater(
          c.rpc('guest_submit_review', {
            'p_booking_id': const Uuid().v4(),
            'p_rating': 5,
            'p_comment': 'Isolation suite: this must be refused.',
            'p_idempotency_key': const Uuid().v4(),
          }),
          raises(refused),
        );
      });

      test('cannot open a support case', () async {
        await expectLater(
          c.rpc('common_create_support_case', {
            'p_type': 'other',
            'p_body': 'Isolation suite: this must be refused.',
            'p_draft_id': const Uuid().v4(),
          }),
          raises(refused),
        );
      });

      test('cannot update the profile', () async {
        await expectLater(
          c.rpc('common_update_profile', {
            'p_full_name': 'Isolation Account C',
            'p_locale': 'ar',
          }),
          raises(refused),
        );
      });

      test('can ask to delete the account', () async {
        // Only the request is sent: confirming it would remove the seed.
        await expectLater(
          c.rpc('common_request_account_deletion', {}),
          completes,
        );
      });

      test('can sign out', () async {
        await c.client.auth.signOut();
        expect(c.client.auth.currentSession, isNull);
      });
    },
    skip: missingDefines({
      'SUPABASE_URL': supabaseUrl,
      'SUPABASE_ANON_KEY': publishableKey,
      'SEED_PROPERTY_DEPOSIT_ID': seedPropertyId,
      'STAGING_TEST_PHONE_C + OTP_C (or EMAIL_C + PASSWORD_C)':
          hasPhone || hasEmail ? 'set' : '',
    }),
  );
}
