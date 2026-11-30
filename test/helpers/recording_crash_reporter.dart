import 'package:on_air/core/logging/crash_reporter.dart';
import 'package:on_air/core/logging/diagnostic_events.dart';

typedef RecordedDiagnostic = ({
  DiagnosticEvent event,
  String? bookingId,
  String? requestId,
});

/// Records what the app asked the crash reporter to do.
final class RecordingCrashReporter implements CrashReporter {
  final errors = <Object>[];
  final diagnostics = <RecordedDiagnostic>[];
  final enabled = <bool>[];

  /// Makes [setEnabled] fail after it was recorded.
  bool failSetEnabled = false;

  List<DiagnosticEvent> get events => [
    for (final diagnostic in diagnostics) diagnostic.event,
  ];

  @override
  void record(Object error, StackTrace stackTrace, {bool fatal = false}) =>
      errors.add(error);

  @override
  void recordDiagnostic(
    DiagnosticEvent event, {
    String? bookingId,
    String? requestId,
  }) => diagnostics.add(
    (event: event, bookingId: bookingId, requestId: requestId),
  );

  @override
  Future<void> setEnabled(bool enabled) async {
    this.enabled.add(enabled);
    if (failSetEnabled) throw StateError('channel unavailable');
  }
}
