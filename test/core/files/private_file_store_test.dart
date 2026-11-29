import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/files/image_sanitizer.dart';
import 'package:on_air/core/files/private_file_store.dart';
import 'package:on_air/core/files/private_file_uploader.dart';

import '../../helpers/fake_private_files.dart';

/// Every fetch of a private file costs money, so these count them: one per file
/// per device, until the file is gone from the device.
void main() {
  late Directory temp;
  late FakePrivateFileServer server;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('onair-private-');
    server = FakePrivateFileServer();
  });

  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  Directory folder() =>
      Directory('${temp.path}${Platform.pathSeparator}private_files');

  PrivateFileStore store() => server.store(folder());

  List<String> storedFiles() => folder().existsSync()
      ? [for (final entry in folder().listSync()) entry.path]
      : const [];

  test('a file is fetched once and then read from the device', () async {
    final files = store();

    final first = await files.fileFor('a1');
    final second = await files.fileFor('a1');

    expect(second.path, first.path);
    expect(first.readAsBytesSync(), server.bytes);
    expect(server.signed, 1);
    expect(server.downloads, 1);
  });

  test('the stored file outlives the app run', () async {
    await store().fileFor('a1');

    await store().fileFor('a1');

    expect(server.signed, 1);
    expect(server.downloads, 1);
  });

  test('a file deleted from the device is fetched again', () async {
    final files = store();
    final stored = await files.fileFor('a1');
    stored.deleteSync();

    final again = await files.fileFor('a1');

    expect(again.existsSync(), isTrue);
    expect(server.downloads, 2);
  });

  test('requests for the same file share one fetch', () async {
    final gate = server.gate = Completer<void>();
    final files = store();

    final both = Future.wait([files.fileFor('a1'), files.fileFor('a1')]);
    gate.complete();
    await both;

    expect(server.signed, 1);
    expect(server.downloads, 1);
  });

  test('a failed fetch stores nothing and the next signs a new URL', () async {
    server.fail = true;
    final files = store();

    await expectLater(files.fileFor('a1'), throwsA(isA<HttpException>()));
    expect(storedFiles(), isEmpty);

    server.fail = false;
    await files.fileFor('a1');
    expect(server.signed, 2);
    expect(storedFiles(), hasLength(1));
  });

  test('an empty answer is not stored', () async {
    server.bytes = const [];

    await expectLater(
      store().fileFor('a1'),
      throwsA(isA<FileSystemException>()),
    );
    expect(storedFiles(), isEmpty);
  });

  test('neither the URL nor the id is written to disk', () async {
    final file = await store().fileFor('../a1');

    expect(file.parent.path, folder().path);
    expect(file.path, isNot(contains('a1.')));
    expect(file.path, isNot(contains('files.onair.test')));
    expect(storedFiles(), hasLength(1));
  });

  test('clear deletes every stored file', () async {
    final files = store();
    await files.fileFor('a1');
    await files.fileFor('a2');

    await files.clear();

    expect(folder().existsSync(), isFalse);
  });

  test('a fetch that ends after clear leaves nothing', () async {
    final gate = server.gate = Completer<void>();
    final files = store();
    final pending = expectLater(
      files.fileFor('a1'),
      throwsA(isA<FileSystemException>()),
    );
    await server.downloading.future;

    await files.clear();
    gate.complete();
    await pending;

    expect(storedFiles(), isEmpty);
  });

  test('an uploaded photo is never downloaded back', () async {
    final files = store();
    final uploader = const PrivateFileUploader(
      signer: FakeUploadSigner('uploaded-1'),
      putClient: FakePutClient(),
    ).keepingCopiesIn(files);
    final source = File('${temp.path}${Platform.pathSeparator}photo.jpg')
      ..writeAsBytesSync([7, 7, 7]);

    await uploader
        .upload(
          PreparedFile(tempPath: source.path, sizeBytes: 3, mime: 'image/jpeg'),
          draftId: 'draft-1',
        )
        .drain<void>();
    final shown = await files.fileFor('uploaded-1');

    expect(shown.readAsBytesSync(), [7, 7, 7]);
    expect(source.existsSync(), isFalse);
    expect(server.signed, 0);
    expect(server.downloads, 0);

    await uploader.discard('uploaded-1');
    expect(shown.existsSync(), isFalse);
  });

  test('an uploaded PDF is not kept', () async {
    final uploader = const PrivateFileUploader(
      signer: FakeUploadSigner('uploaded-2'),
      putClient: FakePutClient(),
    ).keepingCopiesIn(store());
    final source = File('${temp.path}${Platform.pathSeparator}receipt.pdf')
      ..writeAsBytesSync([1]);

    await uploader
        .upload(
          PreparedFile(
            tempPath: source.path,
            sizeBytes: 1,
            mime: 'application/pdf',
          ),
          draftId: 'draft-1',
        )
        .drain<void>();

    expect(storedFiles(), isEmpty);
  });
}
