import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide ErrorCode;
import 'package:uuid/uuid.dart';

import 'helpers/isolation.dart';

/// 008 T012: one guest cannot see or change another guest's reviews,
/// favorites or notifications (FR-002). Guest B needs at least one of each.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group(
    'review, favorite and notification isolation',
    () {
      late StagingGuest a;
      late StagingGuest b;

      setUpAll(() async {
        a = await StagingGuest.withPhone(phoneA, otpA);
        b = await StagingGuest.withPhone(phoneB, otpB);
      });

      tearDownAll(() async {
        await a.close();
        await b.close();
      });

      test('A cannot read B’s reviews or review B’s booking', () async {
        Future<List<Map<String, dynamic>>> theirReviews() => b.client
            .from('property_reviews')
            .select('id,booking_id,rating,comment,status')
            .eq('guest_user_id', b.id)
            .order('id');
        final before = await theirReviews();
        expect(before, isNotEmpty, reason: 'P4 seed: guest B needs a review');
        final bookingId = before.first['booking_id'] as String;

        // Approved reviews are public only through the listing's review list,
        // never as another guest's rows.
        expect(
          await visibleRows(
            a.client
                .from('property_reviews')
                .select('id')
                .eq('guest_user_id', b.id),
          ),
          isEmpty,
        );
        expect(
          await visibleRows(
            a.client
                .from('property_reviews')
                .select('id')
                .eq('id', before.first['id'] as String),
          ),
          isEmpty,
        );
        await expectLater(
          a.reviews.submit(
            bookingId: bookingId,
            rating: 1,
            comment: 'Isolation suite: this must be refused.',
            idempotencyKey: const Uuid().v4(),
          ),
          failsWith({ErrorCode.notFound}),
        );
        expect(await theirReviews(), before);
      });

      test('A cannot list, add or remove B’s favorites', () async {
        final before = await b.favorites.listPropertyIds(b.id);
        expect(before, isNotEmpty, reason: 'P4 seed: guest B needs a favorite');

        expect(
          await visibleRows(
            a.client
                .from('favorites')
                .select('property_id')
                .eq('user_id', b.id),
          ),
          isEmpty,
        );
        await expectLater(
          a.client.from('favorites').insert({
            'user_id': b.id,
            'property_id': before.first,
          }),
          throwsA(
            isA<PostgrestException>().having(
              (error) => error.code,
              'code',
              rowLevelRefusal,
            ),
          ),
        );
        // A delete outside the caller's rows matches nothing.
        await a.favorites.remove(b.id, before.first);

        expect(await b.favorites.listPropertyIds(b.id), before);
      });

      test('A cannot read or mark B’s notifications', () async {
        final theirs = [
          for (final item in await b.notifications.list()) item.id,
        ];
        expect(
          theirs,
          isNotEmpty,
          reason: 'P4 seed: guest B needs a notification',
        );
        Future<List<Map<String, dynamic>>> readState() => b.client
            .from('notifications')
            .select('id,read_at')
            .inFilter('id', theirs)
            .order('id');
        final before = await readState();

        final mine = {for (final item in await a.notifications.list()) item.id};
        expect(mine.intersection(theirs.toSet()), isEmpty);
        expect(
          await visibleRows(
            a.client.from('notifications').select('id').inFilter('id', theirs),
          ),
          isEmpty,
        );
        await a.notifications.markRead(theirs);

        expect(await readState(), before);
      });
    },
    skip: missingDefines(twoGuestDefines),
  );
}
