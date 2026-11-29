import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:on_air/features/bookings/domain/booking_status.dart';
import 'package:uuid/uuid.dart';

import 'helpers/isolation.dart';

/// One guest cannot read, answer or attach to another guest's support case or
/// booking (FR-002).
///
/// Guest B opens the target case here. The draft id is fixed and the server
/// returns the same case for it, so reruns add nothing.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const seedDraftId = '6f1b2c3d-4a5e-4f60-8b71-92a3b4c5d6e7';

  group('support case isolation', () {
    late StagingGuest a;
    late StagingGuest b;
    late String caseId;

    setUpAll(() async {
      a = await StagingGuest.withPhone(phoneA, otpA);
      b = await StagingGuest.withPhone(phoneB, otpB);
      final created = Map<String, dynamic>.from(
        await b.rpc('common_create_support_case', {
              'p_type': 'other',
              'p_body': 'Isolation suite seed case. Please ignore.',
              'p_draft_id': seedDraftId,
            })
            as Map,
      );
      caseId = created['case_id'] as String;
    });

    tearDownAll(() async {
      await a.close();
      await b.close();
    });

    Future<Map<String, dynamic>> theirCase() async => Map<String, dynamic>.from(
      await b.rpc('common_get_support_case', {'p_case_id': caseId}) as Map,
    );

    test('A cannot read B’s case by id or in a list', () async {
      await expectLater(
        a.rpc('common_get_support_case', {'p_case_id': caseId}),
        raises({'NOT_FOUND'}),
      );
      final page = Map<String, dynamic>.from(
        await a.rpc('common_list_my_support_cases', {'p_limit': 50}) as Map,
      );
      expect(
        [for (final item in page['items'] as List) (item as Map)['id']],
        isNot(contains(caseId)),
      );
      expect(
        await visibleRows(
          a.client.from('support_cases').select('id').eq('id', caseId),
        ),
        isEmpty,
      );
      expect(
        await visibleRows(
          a.client.from('case_messages').select('id').eq('case_id', caseId),
        ),
        isEmpty,
      );
    });

    test('A cannot reply to B’s case', () async {
      final before = (await theirCase())['messages'];

      await expectLater(
        a.rpc('common_reply_support_case', {
          'p_case_id': caseId,
          'p_body': 'Isolation suite: this must be refused.',
          'p_draft_id': const Uuid().v4(),
        }),
        raises({'NOT_FOUND'}),
      );

      expect((await theirCase())['messages'], before);
    });

    test('A cannot open a case about B’s booking', () async {
      final theirBookingId = await _firstBookingId(b);

      await expectLater(
        a.rpc('common_create_support_case', {
          'p_type': 'booking',
          'p_body': 'Isolation suite: this must be refused.',
          'p_draft_id': const Uuid().v4(),
          'p_booking_id': theirBookingId,
        }),
        raises({'NOT_FOUND'}),
      );
    });
  }, skip: missingDefines(twoGuestDefines));
}

Future<String> _firstBookingId(StagingGuest guest) async {
  for (final tab in BookingTab.values) {
    final page = await guest.bookings.listBookings(tab);
    if (page.items.isNotEmpty) return page.items.first.id;
  }
  fail('P4 seed: guest B needs a booking');
}
