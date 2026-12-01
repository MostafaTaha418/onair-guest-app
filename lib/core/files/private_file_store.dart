import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:on_air/core/files/file_url_cache.dart';
import 'package:path_provider/path_provider.dart';

typedef PrivateFileDownload = Future<void> Function(Uri url, String savePath);

/// Private files (support attachments, claim evidence) kept in the app's own
/// storage, so each one is fetched from the server once. A file is keyed by its
/// attachment id, whose bytes never change, and is fetched again only when it is
/// no longer on the device. The signed URL is never written. Sign-out deletes
/// everything here (constitution IV).
final class PrivateFileStore {
  PrivateFileStore({
    required this._urls,
    this._directory = appPrivateFilesDirectory,
    this._download = downloadPrivateFile,
  });

  final FileUrlCache _urls;
  final Future<Directory> Function() _directory;
  final PrivateFileDownload _download;
  final Map<String, Future<File>> _loading = {};

  /// Moves on at every [clear], so work started before it writes nothing.
  var _generation = 0;

  /// The file on the device, fetched first if it is not there. Callers that ask
  /// for the same file at the same time share one fetch.
  Future<File> fileFor(String attachmentId) =>
      _loading[attachmentId] ??= _load(attachmentId).whenComplete(() {
        // A block body: returning the removed future would wait on itself.
        unawaited(_loading.remove(attachmentId));
      });

  /// Keeps a copy of a file this device just uploaded, so it is never
  /// downloaded back.
  Future<void> keep(String attachmentId, String sourcePath) async {
    final generation = _generation;
    final target = await _fileOf(attachmentId);
    if (generation != _generation) return;
    target.parent.createSync(recursive: true);
    File(sourcePath).copySync(target.path);
  }

  Future<void> remove(String attachmentId) async {
    final file = await _fileOf(attachmentId);
    if (file.existsSync()) file.deleteSync();
  }

  Future<void> clear() async {
    _generation++;
    _loading.clear();
    final directory = await _directory();
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  }

  Future<File> _load(String attachmentId) async {
    final generation = _generation;
    final target = await _fileOf(attachmentId);
    if (target.existsSync() && target.lengthSync() > 0) return target;
    final url = await _urls.urlFor(attachmentId);
    // Written aside first: a broken download never looks like a stored file.
    final part = File('${target.path}.$generation.part');
    try {
      part.parent.createSync(recursive: true);
      await _download(url, part.path);
      if (generation != _generation) {
        throw const FileSystemException('The private files were cleared');
      }
      if (!part.existsSync() || part.lengthSync() == 0) {
        throw const FileSystemException('The private file arrived empty');
      }
      return part.renameSync(target.path);
    } on Object {
      // The next try signs a fresh URL.
      _urls.invalidate(attachmentId);
      if (part.existsSync()) part.deleteSync();
      rethrow;
    }
  }

  /// The name is a digest, so no id can point outside the folder.
  Future<File> _fileOf(String attachmentId) async {
    final directory = await _directory();
    final name = sha256.convert(utf8.encode(attachmentId));
    return File('${directory.path}${Platform.pathSeparator}$name');
  }
}

/// Android keeps the app's files out of backups by the manifest rules; on iOS
/// the caches folder is the one that never reaches iCloud.
Future<Directory> appPrivateFilesDirectory() async {
  final root = Platform.isIOS
      ? await getApplicationCacheDirectory()
      : await getApplicationSupportDirectory();
  return Directory('${root.path}${Platform.pathSeparator}private_files');
}

/// A bare client: no session header and no request logging for signed URLs.
Future<void> downloadPrivateFile(Uri url, String savePath) async {
  final client = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );
  try {
    await client.download(url.toString(), savePath);
  } finally {
    client.close();
  }
}
