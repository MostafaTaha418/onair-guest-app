import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:on_air/core/storage/secure_store.dart';
import 'package:path_provider/path_provider.dart';

import '../test/helpers/sign_out_purge_journey.dart';

/// 008 T024 (FR-008) on a real device: the sign-out purge against the
/// platform keystore and the app support folder. The session removal itself is
/// covered by `test/core/auth/secure_session_storage_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign-out leaves nothing personal on the device', (tester) async {
    final support = await getApplicationSupportDirectory();
    // A folder of its own, so the run never touches the app's real cache.
    final directory = support.createTempSync('sign_out_check');
    addTearDown(() => directory.deleteSync(recursive: true));

    await expectSignOutLeavesNothingPersonal(
      secureStore: FlutterSecureStore(),
      cacheDirectory: directory,
    );
  });
}
