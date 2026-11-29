import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/isolation.dart';

/// One guest cannot read or change another guest's profile (FR-002). The test
/// renames guest A's own seeded profile.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('profiles are isolated by auth.uid()', () async {
    final a = await StagingGuest.withPhone(phoneA, otpA);
    final b = await StagingGuest.withPhone(phoneB, otpB);
    final visitor = StagingGuest.visitor();
    addTearDown(() async {
      await a.close();
      await b.close();
      await visitor.close();
    });
    Future<Map<String, dynamic>> profileB() => b.client
        .from('profiles')
        .select('id,full_name,accepted_terms_version,accepted_terms_at')
        .eq('id', b.id)
        .single();
    final before = await profileB();

    expect(
      await visibleRows(a.client.from('profiles').select('id').eq('id', b.id)),
      isEmpty,
    );
    await a.rpc('common_update_profile', {
      'p_full_name': 'Isolation Account A',
      'p_locale': 'ar',
    });

    expect(await profileB(), before);
    expect(
      await visibleRows(visitor.client.from('profiles').select('id')),
      isEmpty,
    );
  }, skip: missingDefines(twoGuestDefines));
}
