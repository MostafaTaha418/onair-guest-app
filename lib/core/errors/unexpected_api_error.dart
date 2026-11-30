import 'package:on_air/core/logging/crash_reporter.dart';

/// An error the app could not explain to the guest: the branch that shows the
/// reference number. It never holds the server's message, only its code.
final class UnexpectedApiError implements CorrelatedError, Exception {
  UnexpectedApiError({required String code, this.requestId})
    : code = _codeShape.hasMatch(code) ? code : 'UNKNOWN';

  /// `INTERNAL`, `PGRST301`: anything else may be text.
  static final _codeShape = RegExp(r'^[A-Z][A-Z0-9_]{0,63}$');

  final String code;

  @override
  final String? requestId;

  @override
  String toString() => 'unexpected server error $code';
}
