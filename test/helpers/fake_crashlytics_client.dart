import 'package:on_air/core/logging/crashlytics_crash_reporter.dart';

typedef RecordedError = ({String text, StackTrace stack, bool fatal});

/// Records what would leave the device through Crashlytics.
final class FakeCrashlyticsClient implements CrashlyticsClient {
  FakeCrashlyticsClient({this.failSends = false});

  /// Makes every report, key and breadcrumb call throw.
  final bool failSends;

  /// Every call in order, by method name.
  final calls = <String>[];
  final collection = <bool>[];
  final errors = <RecordedError>[];
  final keys = <(String, String)>[];
  final breadcrumbs = <String>[];

  /// The calls that carry data to Crashlytics.
  List<String> get sends => [
    for (final call in calls)
      if (call == 'recordError' || call == 'setCustomKey' || call == 'log')
        call,
  ];

  /// Every string handed to the client, for "never contains" assertions.
  String get everything => [
    for (final error in errors) error.text,
    for (final (key, value) in keys) '$key=$value',
    ...breadcrumbs,
  ].join('\n');

  void reset() {
    calls.clear();
    collection.clear();
    errors.clear();
    keys.clear();
    breadcrumbs.clear();
  }

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    calls.add('setCollectionEnabled');
    collection.add(enabled);
  }

  @override
  Future<void> deleteUnsentReports() async {
    calls.add('deleteUnsentReports');
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    required bool fatal,
  }) async {
    _send('recordError');
    errors.add((text: error.toString(), stack: stackTrace, fatal: fatal));
  }

  @override
  Future<void> setCustomKey(String key, String value) async {
    _send('setCustomKey');
    keys.add((key, value));
  }

  @override
  Future<void> log(String message) async {
    _send('log');
    breadcrumbs.add(message);
  }

  void _send(String call) {
    calls.add(call);
    if (failSends) throw StateError('channel unavailable');
  }
}
