@Tags(['golden'])
library;

import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/bookings/data/bookings_cache.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/domain/bookings_repository.dart';
import 'package:on_air/features/bookings/presentation/booking_details_cubit.dart';
import 'package:on_air/features/bookings/presentation/booking_details_screen.dart';
import 'package:on_air/features/reviews/data/memory_reviews_write_repository.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:on_air/features/reviews/presentation/review_cubit.dart';
import 'package:on_air/features/reviews/presentation/review_screen.dart';
import 'package:on_air/features/stay/data/mock_stay_server.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../helpers/fake_booking_backend.dart';
import '../../helpers/fake_connectivity.dart';
import '../../helpers/gated_reviews_repository.dart';

/// T013 (US2): the review screen and the booking's review states, each across
/// Light/Dark, Arabic RTL/English LTR, 1.0/1.3× text and 320/800 dp.
const _booking = 'b0000000-0000-4000-8000-000000000005';
const _height = 760.0;
const _keyboard = 300.0;

typedef _Variant = ({
  ThemeMode mode,
  Locale locale,
  double scale,
  double width,
});

Widget _surface(_Variant variant, Widget child, {double keyboard = 0}) =>
    SizedBox(
      width: variant.width,
      height: _height,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: variant.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: OnAirTheme.light,
        darkTheme: OnAirTheme.dark,
        themeMode: variant.mode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(variant.scale),
            viewInsets: EdgeInsets.only(bottom: keyboard),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: child,
      ),
    );

Widget _review(void Function(ReviewCubit, GatedReviewsRepository) prepare) {
  final reviews = GatedReviewsRepository();
  final cubit = ReviewCubit(reviews: reviews, bookingId: _booking);
  prepare(cubit, reviews);
  return BlocProvider<ConnectivityCubit>.value(
    value: FakeConnectivity().createCubit(),
    child: BlocProvider<ReviewCubit>.value(
      value: cubit,
      child: const ReviewScreen(bookingId: _booking),
    ),
  );
}

Map<String, (Widget Function(), double)> _reviewScenarios() => {
  'no stars': (() => _review((_, _) {}), 0),
  'stars chosen': (
    () => _review(
      (cubit, _) => cubit
        ..setRating(4)
        ..setComment('المكان نظيف وقريب من البحر.'),
    ),
    0,
  ),
  'submitting': (
    () => _review((cubit, _) {
      cubit.setRating(5);
      unawaited(cubit.submit());
    }),
    0,
  ),
  'retryable error': (
    () => _review((cubit, reviews) {
      cubit
        ..setRating(3)
        ..setComment('تعليق طويل ' * 52);
      unawaited(cubit.submit());
      reviews.fail('COMMENT_TOO_LONG');
    }),
    0,
  ),
  'final error': (
    () => _review((cubit, reviews) {
      cubit.setRating(3);
      unawaited(cubit.submit());
      reviews.fail('ALREADY_REVIEWED');
    }),
    0,
  ),
  'keyboard open': (
    () => _review((cubit, _) => cubit.setRating(4)),
    _keyboard,
  ),
};

/// A checked-out booking; [prepare] shapes its review on the mock server.
Widget _details(
  Future<void> Function(MemoryReviewsWriteRepository) prepare,
) {
  final backend = FakeBookingBackend(
    actionRegistry: BookingActionRegistry.g5(),
  );
  final reviews = MemoryReviewsWriteRepository(
    bookings: backend.server,
    latency: Duration.zero,
    now: () => DateTime.utc(2026, 11, 1, 10),
  );
  final connectivity = FakeConnectivity().createCubit();
  final cubit = BookingDetailsCubit(
    bookings: backend.server,
    cache: backend.cache,
    arrival: backend.arrivalInstructions,
    signals: backend.signals,
    connectivity: connectivity,
    bookingId: _booking,
  );
  unawaited(() async {
    await prepare(reviews);
    await cubit.load();
  }());
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<BookingsRepository>.value(value: backend.server),
      RepositoryProvider<BookingsCache>.value(value: backend.cache),
      RepositoryProvider<BookingActionRegistry>.value(
        value: BookingActionRegistry.g5(),
      ),
      RepositoryProvider<MockStayServer?>.value(value: null),
    ],
    child: BlocProvider<ConnectivityCubit>.value(
      value: connectivity,
      child: BlocProvider<BookingDetailsCubit>.value(
        value: cubit,
        child: const BookingDetailsScreen(bookingId: _booking),
      ),
    ),
  );
}

Future<void> _submit(MemoryReviewsWriteRepository reviews) => reviews.submit(
  bookingId: _booking,
  rating: 4,
  comment: 'المكان نظيف وقريب من البحر، والاستضافة كانت ممتازة.',
  idempotencyKey: 'golden',
);

Map<String, (Widget Function(), double)> _detailsScenarios() => {
  'rate action': (() => _details((_) async {}), 0),
  'under review': (() => _details(_submit), 0),
  'published': (
    () => _details((reviews) async {
      await _submit(reviews);
      await reviews.moderate(_booking, ReviewStatus.published);
    }),
    0,
  ),
  'not accepted': (
    () => _details((reviews) async {
      await _submit(reviews);
      await reviews.moderate(_booking, ReviewStatus.rejected);
    }),
    0,
  ),
};

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
    CairoTime.initialize();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async =>
              Directory.systemTemp.createTempSync('on_air_review_goldens').path,
        );
  });

  final groups = {
    'review_screen': (_reviewScenarios, 3),
    'booking_review': (_detailsScenarios, 4),
  };

  for (final group in groups.entries) {
    final (scenarios, columns) = group.value;
    final rows = (scenarios().length / columns).ceil();
    for (final (themeName, mode) in [
      ('light', ThemeMode.light),
      ('dark', ThemeMode.dark),
    ]) {
      for (final (localeName, locale) in [
        ('ar_rtl', const Locale('ar')),
        ('en_ltr', const Locale('en')),
      ]) {
        for (final (scaleName, scale) in [('1_0', 1.0), ('1_3', 1.3)]) {
          for (final width in [320.0, 800.0]) {
            final name =
                '${themeName}_${localeName}_${scaleName}_${width.toInt()}';
            final variant = (
              mode: mode,
              locale: locale,
              scale: scale,
              width: width,
            );
            unawaited(
              goldenTest(
                '${group.key} — $name',
                fileName: '${group.key}_$name',
                constraints: BoxConstraints(
                  maxWidth: columns * (width + 40),
                  maxHeight: rows * (_height + 80),
                ),
                pumpBeforeTest: (tester) async {
                  for (var frame = 0; frame < 6; frame++) {
                    await tester.pump(const Duration(milliseconds: 100));
                  }
                },
                builder: () => GoldenTestGroup(
                  columns: columns,
                  children: [
                    for (final scenario in scenarios().entries)
                      GoldenTestScenario(
                        name: scenario.key,
                        child: _surface(
                          variant,
                          scenario.value.$1(),
                          keyboard: scenario.value.$2,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }
        }
      }
    }
  }
}
