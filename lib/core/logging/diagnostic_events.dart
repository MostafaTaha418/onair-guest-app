/// The diagnostic events of Guest Plan §15. An event carries its [wireName]
/// and the allowed IDs only, never free text (contracts/crash-reporting.md).
enum DiagnosticEvent {
  paymentStarted('payment_started'),
  paymentReturnReceived('payment_return_received'),
  paymentVerified('payment_verified'),
  paymentVerificationTimeout('payment_verification_timeout'),
  bookingCancelRequested('booking_cancel_requested');

  const DiagnosticEvent(this.wireName);

  final String wireName;
}
