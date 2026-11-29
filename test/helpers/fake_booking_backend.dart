import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_air/core/cache/json_file_cache.dart';
import 'package:on_air/core/files/private_file_store.dart';
import 'package:on_air/core/realtime/notification_signal.dart';
import 'package:on_air/core/storage/secure_store.dart';
import 'package:on_air/features/booking/data/payment_attempt_store.dart';
import 'package:on_air/features/booking/domain/booking_flow_repository.dart';
import 'package:on_air/features/bookings/data/arrival_instructions_store.dart';
import 'package:on_air/features/bookings/data/bookings_cache.dart';
import 'package:on_air/features/bookings/data/mock_booking_server.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/domain/bookings_repository.dart';
import 'package:on_air/features/listings/data/mock_listings_repository.dart';
import 'package:on_air/features/notifications/domain/notifications_repository.dart';
import 'package:on_air/features/stay/data/action_attempt_store.dart';
import 'package:on_air/features/stay/data/mock_stay_server.dart';
import 'package:on_air/features/stay/domain/stay_repository.dart';

import 'fake_private_files.dart';

/// The whole mock backend for booking tests: a [MockBookingServer] over the
/// real JSON fixtures on disk, a controllable signal source, and the three
/// local stores, all deterministic (fixed clock, zero latency).
final class FakeBookingBackend {
  FakeBookingBackend({
    bool startVerified = true,
    bool includeG3Fixtures = false,
    this.actionRegistry,
  }) {
    // One pinned clock for the whole mock backend: the booking server, the
    // stay server and the listings availability all read the same «today»,
    // so fixed fixture dates never drift past the real clock.
    DateTime clock() => DateTime.utc(2026, 11, 1, 10);
    listings = MockListingsRepository(
      // Sync IO wrapped in an async signature: real async file reads never
      // complete under the fake async zone of a widget test.
      loader: (path) => File(path).existsSync()
          ? Future.value(File(path).readAsStringSync())
          : rootBundle.loadString(path),
      latency: Duration.zero,
      now: clock,
    );
    signals = ControllableNotificationSignalSource();
    server = MockBookingServer(
      listings: listings,
      signals: signals,
      loader: (path) => File(path).existsSync()
          ? Future.value(File(path).readAsStringSync())
          : rootBundle.loadString(path),
      latency: Duration.zero,
      now: clock,
      startVerified: startVerified,
      includeG3Fixtures: includeG3Fixtures,
    );
    stay = MockStayServer(
      bookings: server,
      loader: (path) => File(path).existsSync()
          ? Future.value(File(path).readAsStringSync())
          : rootBundle.loadString(path),
      latency: Duration.zero,
      now: clock,
    );
    secureStore = InMemorySecureStore();
    actionAttempts = ActionAttemptStore(secureStore);
    paymentAttempts = PaymentAttemptStore(secureStore);
    arrivalInstructions = ArrivalInstructionsStore(secureStore);
    _tempDirectory = Directory.systemTemp.createTempSync('on_air_g2_test');
    cache = BookingsCache(
      JsonFileCache(
        directory: _tempDirectory,
        fileName: 'bookings_cache.json',
        schema: 1,
      ),
    );
    privateFiles = fileServer.store(
      Directory(
        '${_tempDirectory.path}${Platform.pathSeparator}private_files',
      ),
    );
  }

  /// Counts what private photos cost: signed links and downloads.
  final FakePrivateFileServer fileServer = FakePrivateFileServer();
  late final PrivateFileStore privateFiles;

  late final MockListingsRepository listings;
  late final ControllableNotificationSignalSource signals;
  late final MockBookingServer server;
  late final MockStayServer stay;
  late final InMemorySecureStore secureStore;
  late final ActionAttemptStore actionAttempts;
  final BookingActionRegistry? actionRegistry;
  late final PaymentAttemptStore paymentAttempts;
  late final ArrivalInstructionsStore arrivalInstructions;
  late final BookingsCache cache;
  late final Directory _tempDirectory;

  /// Widget tests must remove the temp directory themselves.
  void dispose() {
    if (_tempDirectory.existsSync()) {
      _tempDirectory.deleteSync(recursive: true);
    }
  }

  /// The provider stack the real app gets from bootstrap, for tests that
  /// build the full app widget.
  List<RepositoryProvider<Object?>> appProviders() => [
    RepositoryProvider<BookingsRepository>.value(value: server),
    RepositoryProvider<BookingFlowRepository>.value(value: server),
    RepositoryProvider<NotificationsRepository>.value(value: server),
    RepositoryProvider<NotificationSignalSource>.value(value: signals),
    RepositoryProvider<SecureStore>.value(value: secureStore),
    RepositoryProvider<PaymentAttemptStore>.value(value: paymentAttempts),
    RepositoryProvider<ArrivalInstructionsStore>.value(
      value: arrivalInstructions,
    ),
    RepositoryProvider<BookingsCache>.value(value: cache),
    RepositoryProvider<BookingActionRegistry>.value(
      value: actionRegistry ?? BookingActionRegistry.g2(),
    ),
    RepositoryProvider<MockBookingServer?>.value(value: server),
    RepositoryProvider<StayRepository>.value(value: stay),
    RepositoryProvider<PrivateFileStore>.value(value: privateFiles),
    RepositoryProvider<MockStayServer?>.value(value: stay),
    RepositoryProvider<ActionAttemptStore>.value(value: actionAttempts),
  ];
}
