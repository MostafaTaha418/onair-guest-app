import 'package:on_air/core/logging/diagnostic_events.dart';

/// A handled error that carries the server's request reference, so its report
/// can be matched with the server's logs.
abstract interface class CorrelatedError {
  String? get requestId;
}

/// Crash monitoring as the rest of the app sees it. Features never import the
/// crash tool (Constitution VII).
abstract interface class CrashReporter {
  /// An uncaught error is [fatal]; a handled one that is still worth
  /// reporting is not.
  void record(Object error, StackTrace stackTrace, {bool fatal = false});

  void recordDiagnostic(
    DiagnosticEvent event, {
    String? bookingId,
    String? requestId,
  });

  /// Follows the guest's «إرسال تقارير الأعطال» preference.
  // The signature is fixed by contracts/crash-reporting.md.
  // ignore: avoid_positional_boolean_parameters
  Future<void> setEnabled(bool enabled);
}

/// Used in mock mode and tests: nothing leaves the device.
final class NoopCrashReporter implements CrashReporter {
  const NoopCrashReporter();

  @override
  void record(Object error, StackTrace stackTrace, {bool fatal = false}) {}

  @override
  void recordDiagnostic(
    DiagnosticEvent event, {
    String? bookingId,
    String? requestId,
  }) {}

  @override
  Future<void> setEnabled(bool enabled) async {}
}
