import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/storage/secure_store.dart';
import 'package:on_air/features/account_gate/application/personal_data_resetter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/sign_out_purge_journey.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('sign-out leaves nothing personal behind', () async {
    final directory = Directory.systemTemp.createTempSync('onair_sign_out');
    addTearDown(() => directory.deleteSync(recursive: true));

    await expectSignOutLeavesNothingPersonal(
      secureStore: InMemorySecureStore(),
      cacheDirectory: directory,
    );
  });

  test('one failing store never keeps the others', () async {
    final cleared = <String>[];
    final resetter = CompositePersonalDataResetter([
      () async => cleared.add('first'),
      () async => throw StateError('disk'),
      () async => cleared.add('last'),
    ]);

    await expectLater(resetter.resetPersonalData(), throwsStateError);

    expect(cleared, ['first', 'last']);
  });
}
