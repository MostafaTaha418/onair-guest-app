import 'dart:async';

/// Server said the account is incomplete or the phone is unverified; AuthCubit
/// refreshes the account so the router can redirect (research R9).
abstract final class ProfileGate {
  static final _controller = StreamController<void>.broadcast();

  static Stream<void> get events => _controller.stream;

  static void notify() => _controller.add(null);

  static final _staffController = StreamController<void>.broadcast();

  /// A `guest_*` call answered `STAFF_ACCOUNT_NOT_ALLOWED`: the session
  /// belongs to platform staff and AuthCubit ends it (backend #103).
  static Stream<void> get staffEvents => _staffController.stream;

  static void notifyStaff() => _staffController.add(null);
}
