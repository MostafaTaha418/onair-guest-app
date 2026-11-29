@Tags(['golden'])
library;

import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/core/money/money.dart';
import 'package:on_air/core/time/date_only.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/features/listings/domain/approved_review.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';
import 'package:on_air/features/listings/domain/property_details.dart';
import 'package:on_air/features/property/presentation/reviews_screen.dart';
import 'package:on_air/features/property/presentation/widgets/property_reviews_section.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/fake_listings_repository.dart';

/// T028 (US3): the reviews section and the full list, with approved reviews,
/// with none, and after a failed load. Light/Dark, Arabic RTL/English LTR,
/// 1.0/1.3× text, 320/800 dp.
const _height = 640.0;
const _columns = 3;

/// Names arrive already shortened by the server.
final _reviews = [
  ApprovedReview(
    id: 'r1',
    rating: 5,
    comment: 'شقة نظيفة والموقع ممتاز، والاستضافة كانت رائعة.',
    createdOn: DateOnly(2026, 9, 14),
    reviewerShortName: 'أحمد م.',
  ),
  ApprovedReview(
    id: 'r2',
    rating: 4,
    comment: null,
    createdOn: DateOnly(2026, 8, 30),
    reviewerShortName: 'منى س.',
  ),
  ApprovedReview(
    id: 'r3',
    rating: 2,
    comment: 'Great location, but the AC was noisy at night.',
    createdOn: DateOnly(2026, 7, 2),
    reviewerShortName: 'John D.',
  ),
];

PropertyDetails _details(List<ApprovedReview> latest) => PropertyDetails(
  id: 'p1',
  title: 'شقة 3 غرف بإطلالة',
  description: '',
  propertyType: 'apartment',
  areaName: 'رأس البر',
  cityName: 'دمياط',
  governorateName: 'دمياط',
  addressText: null,
  images: const [],
  areaSqm: null,
  bedrooms: 3,
  bathrooms: 2,
  maxGuests: 6,
  amenities: const [],
  rules: const StayRules(
    checkInTime: '14:00',
    checkOutTime: '12:00',
    visitorsAllowed: false,
    maxVisitors: null,
    houseRules: null,
  ),
  policy: const PolicySummary(
    depositType: DepositType.full,
    depositPercentBp: null,
    depositAmount: null,
    freeCancellationHours: 24,
  ),
  nightlyPrice: Money(150000),
  ratingAvg: latest.isEmpty ? null : 4.6,
  reviewCount: latest.isEmpty ? 0 : 12,
  latestReviews: latest,
  termsVersion: 't1',
);

Widget _section(List<ApprovedReview> latest) => Scaffold(
  body: SingleChildScrollView(
    padding: const EdgeInsetsDirectional.all(Dimens.space16),
    child: PropertyReviewsSection(details: _details(latest)),
  ),
);

Widget _screen(Object response) {
  final listings = FakeListingsRepository()..reviewsResponses.add(response);
  return RepositoryProvider<ListingsRepository>.value(
    value: listings,
    child: BlocProvider<ConnectivityCubit>.value(
      value: FakeConnectivity().createCubit(),
      child: const ReviewsScreen(propertyId: 'p1'),
    ),
  );
}

Map<String, Widget Function()> _scenarios() => {
  'section': () => _section(_reviews),
  'section without reviews': () => _section(const []),
  'list': () => _screen(ReviewsPage(items: _reviews, nextCursor: null)),
  'list without reviews': () =>
      _screen(const ReviewsPage(items: [], nextCursor: null)),
  'list failed': () => _screen(AppFailure(ErrorMapper.noResponse())),
};

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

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
          final rows = (_scenarios().length / _columns).ceil();
          unawaited(
            goldenTest(
              'approved reviews — $name',
              fileName: 'reviews_$name',
              constraints: BoxConstraints(
                maxWidth: _columns * (width + 40),
                maxHeight: rows * (_height + 80),
              ),
              pumpBeforeTest: (tester) async {
                for (var frame = 0; frame < 4; frame++) {
                  await tester.pump(const Duration(milliseconds: 100));
                }
              },
              builder: () => GoldenTestGroup(
                columns: _columns,
                children: [
                  for (final scenario in _scenarios().entries)
                    GoldenTestScenario(
                      name: scenario.key,
                      child: SizedBox(
                        width: width,
                        height: _height,
                        child: MaterialApp(
                          debugShowCheckedModeBanner: false,
                          locale: locale,
                          supportedLocales: AppLocalizations.supportedLocales,
                          localizationsDelegates:
                              AppLocalizations.localizationsDelegates,
                          theme: OnAirTheme.light,
                          darkTheme: OnAirTheme.dark,
                          themeMode: mode,
                          builder: (context, child) => MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                              textScaler: TextScaler.linear(scale),
                              disableAnimations: true,
                            ),
                            child: child!,
                          ),
                          home: scenario.value(),
                        ),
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
