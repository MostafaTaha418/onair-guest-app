import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:on_air/core/logging/app_logger.dart';
import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/core/logging/diagnostic_events.dart';

/// The part of Crashlytics the app uses. It has no user identifier on
/// purpose: reports are never linked to a guest.
abstract interface class CrashlyticsClient {
  // The signature mirrors the plugin's.
  // ignore: avoid_positional_boolean_parameters
  Future<void> setCollectionEnabled(bool enabled);
  Future<void> deleteUnsentReports();
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    required bool fatal,
  });
  Future<void> setCustomKey(String key, String value);
  Future<void> log(String message);
}

final class FirebaseCrashlyticsClient implements CrashlyticsClient {
  FirebaseCrashlyticsClient([FirebaseCrashlytics? crashlytics])
    : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> setCollectionEnabled(bool enabled) =>
      _crashlytics.setCrashlyticsCollectionEnabled(enabled);

  @override
  Future<void> deleteUnsentReports() => _crashlytics.deleteUnsentReports();

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    required bool fatal,
  }) => _crashlytics.recordError(
    error,
    stackTrace,
    fatal: fatal,
    printDetails: false,
  );

  @override
  Future<void> setCustomKey(String key, String value) =>
      _crashlytics.setCustomKey(key, value);

  @override
  Future<void> log(String message) => _crashlytics.log(message);
}

/// The only form in which an error reaches Crashlytics: its type and a
/// message with personal data, tokens and quoted text removed.
final class RedactedError {
  RedactedError(Object error, {AppLogger? redactor})
    : _text = _describe(error, redactor ?? AppLogger());

  static const maxLength = 300;

  /// A query or fragment: signed-URL signatures, tokens and search text.
  static final _urlQuery = RegExp(r'''[?#][^\s"'<>?#]*=[^\s"'<>]*''');

  // Each pattern also hides a quote that never closes (a cut-off message).
  // An apostrophe inside a word ("can't") does not open a quote.
  static final _quoted = [
    RegExp(r'"(?:\\.|[^"\\])*(?:"|\\?$)'),
    RegExp(
      r"(?<![\p{L}\p{N}])'(?:.*?'(?![\p{L}\p{N}])|.*$)",
      unicode: true,
      dotAll: true,
    ),
    RegExp(r'‘(?:.*?’(?![\p{L}\p{N}])|.*$)', unicode: true, dotAll: true),
    RegExp(r'“[^”]*(?:”|$)'),
    RegExp(r'«[^»]*(?:»|$)'),
  ];

  final String _text;

  static String _describe(Object error, AppLogger redactor) {
    String message;
    try {
      // A FormatException prints the text it failed on.
      message = error is FormatException ? error.message : '$error';
    } on Object {
      message = '[unprintable]';
    }
    message = redactor.redact(message).replaceAll(_urlQuery, '?[query]');
    for (final pattern in _quoted) {
      message = message.replaceAll(pattern, '[text]');
    }
    final text = '${error.runtimeType}: $message';
    if (text.length <= maxLength) return text;
    // Never end on half of a surrogate pair.
    final last = text.codeUnitAt(maxLength - 1);
    final end = (last & 0xFC00) == 0xD800 ? maxLength - 1 : maxLength;
    return text.substring(0, end);
  }

  @override
  String toString() => _text;
}

/// A payment the server had not confirmed when the app stopped waiting.
final class PaymentVerificationTimeout implements Exception {
  const PaymentVerificationTimeout();

  @override
  String toString() => 'the server did not confirm the payment in time';
}

/// Sends only what contracts/crash-reporting.md allows, and nothing at all
/// until [setEnabled] has turned it on.
final class CrashlyticsCrashReporter implements CrashReporter {
  CrashlyticsCrashReporter({
    required this._client,
    required this._flavor,
    AppLogger? redactor,
  }) : _redactor = redactor ?? AppLogger();

  final CrashlyticsClient _client;
  final String _flavor;
  final AppLogger _redactor;
  bool _enabled = false;

  static final _uuidV4 = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );
  static final _token = RegExp(r'^[A-Za-z0-9._:-]{1,64}$');

  /// `/bookings/:id`: fixed words and parameter names, never their values.
  static final _routeTemplate = RegExp(
    r'^(?:/|(?:/(?:[a-z]+(?:-[a-z]+)*|:[A-Za-z]+))+)$',
  );

  @override
  Future<void> setEnabled(bool enabled) async {
    if (!enabled) {
      // Stop first, so nothing slips out while the calls below run.
      _enabled = false;
      await _client.setCollectionEnabled(false);
      await _client.deleteUnsentReports();
      return;
    }
    await _client.setCollectionEnabled(true);
    _enabled = true;
    await setKey('flavor', _flavor);
  }

  @override
  void record(Object error, StackTrace stackTrace, {bool fatal = false}) {
    // The calls start in order with no gap between them, so another report
    // cannot take this one's keys. Every report sets its IDs, even to empty:
    // a key stays on the device until something replaces it.
    _setReportIds(
      requestId: error is CorrelatedError
          ? _allowed('request_id', error.requestId)
          : null,
    );
    _recordError(error, stackTrace, fatal: fatal);
  }

  /// An empty value replaces an ID left over from an earlier report.
  void _setReportIds({String? bookingId, String? requestId}) {
    unawaited(
      _send(() => _client.setCustomKey('booking_id', bookingId ?? '')),
    );
    unawaited(
      _send(() => _client.setCustomKey('request_id', requestId ?? '')),
    );
  }

  void _recordError(Object error, StackTrace stackTrace, {bool fatal = false}) {
    unawaited(
      _send(
        () => _client.recordError(
          RedactedError(error, redactor: _redactor),
          stackTrace,
          fatal: fatal,
        ),
      ),
    );
  }

  @override
  void recordDiagnostic(
    DiagnosticEvent event, {
    String? bookingId,
    String? requestId,
  }) {
    unawaited(
      _recordDiagnostic(
        event,
        _allowed('booking_id', bookingId),
        _allowed('request_id', requestId),
        StackTrace.current,
      ),
    );
  }

  /// Sets a custom key, dropping anything outside the allow-list.
  Future<void> setKey(String key, String value) async {
    final allowed = _allowed(key, value);
    if (allowed == null) return;
    await _send(() => _client.setCustomKey(key, allowed));
  }

  Future<void> _recordDiagnostic(
    DiagnosticEvent event,
    String? bookingId,
    String? requestId,
    StackTrace stackTrace,
  ) async {
    final breadcrumb = [
      event.wireName,
      if (bookingId != null) 'booking_id=$bookingId',
      if (requestId != null) 'request_id=$requestId',
    ].join(' ');
    await _send(() => _client.log(breadcrumb));
    if (event != DiagnosticEvent.paymentVerificationTimeout) return;
    _setReportIds(bookingId: bookingId, requestId: requestId);
    _recordError(const PaymentVerificationTimeout(), stackTrace);
  }

  String? _allowed(String key, String? value) {
    if (value == null) return null;
    final valid = switch (key) {
      'booking_id' => _uuidV4.hasMatch(value),
      'flavor' || 'request_id' =>
        _token.hasMatch(value) && _redactor.redact(value) == value,
      'route' => _routeTemplate.hasMatch(value),
      _ => false,
    };
    return valid ? value : null;
  }

  Future<void> _send(Future<void> Function() call) async {
    if (!_enabled) return;
    try {
      await call();
    } on Object {
      // Reporting must never feed a new error back into the error handlers.
    }
  }
}
