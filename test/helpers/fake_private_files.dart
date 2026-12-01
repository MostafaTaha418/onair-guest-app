import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/files/file_url_cache.dart';
import 'package:on_air/core/files/private_file_image.dart';
import 'package:on_air/core/files/private_file_store.dart';
import 'package:on_air/core/files/private_file_uploader.dart';
import 'package:on_air/features/stay/domain/stay_repository.dart';
import 'package:on_air/features/stay/domain/stay_results.dart';

/// A 1×1 PNG, so a widget test can really decode a "downloaded" photo.
final List<int> onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

/// Lets stored photos decode: reading them is real IO, which only moves on
/// outside the fake clock, and each step needs a frame to continue.
Future<void> settlePrivateImages(WidgetTester tester) async {
  for (var i = 0; i < 150; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    // A few frames first, for the screen to build its photos at all.
    if (i >= 4 && find.byType(PrivateFileImage).evaluate().every(_done)) return;
  }
  fail('A private photo neither showed nor failed');
}

/// Decoded, or showing the retry button.
bool _done(Element photo) {
  var done = false;
  void visit(Element element) {
    final widget = element.widget;
    if ((widget is RawImage && widget.image != null) || widget is IconButton) {
      done = true;
    } else {
      element.visitChildren(visit);
    }
  }

  photo.visitChildren(visit);
  return done;
}

/// The server side of private files, counting what each would have cost.
final class FakePrivateFileServer {
  List<int> bytes = onePixelPng;
  int signed = 0;
  int downloads = 0;
  bool fail = false;

  /// Holds a download open until completed.
  Completer<void>? gate;
  final Completer<void> downloading = Completer<void>();

  PrivateFileStore store(Directory folder) => PrivateFileStore(
    urls: FileUrlCache(_Signing(this)),
    directory: () async => folder,
    download: _download,
  );

  Future<void> _download(Uri url, String savePath) async {
    downloads++;
    if (!downloading.isCompleted) downloading.complete();
    await gate?.future;
    if (fail) throw const HttpException('refused');
    File(savePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }
}

final class _Signing implements StayRepository {
  _Signing(this.server);

  final FakePrivateFileServer server;

  @override
  Future<FileUrl> fileUrl(String attachmentId) async {
    server.signed++;
    return FileUrl(
      url: Uri.parse('https://files.onair.test/${server.signed}'),
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class FakeUploadSigner implements UploadSigner {
  const FakeUploadSigner(this.attachmentId);

  final String attachmentId;

  @override
  Future<UploadSignResponse> sign(UploadSignRequest request) async =>
      UploadSignResponse(
        attachmentId: attachmentId,
        uploadUrl: Uri.parse('https://upload.onair.test/object'),
      );
}

final class FakePutClient implements RawPutClient {
  const FakePutClient();

  @override
  Future<void> put({
    required Uri url,
    required String filePath,
    required String mime,
    required int sizeBytes,
    required CancelToken cancelToken,
    required void Function(int sent, int total) onProgress,
  }) async => onProgress(sizeBytes, sizeBytes);
}
