import 'package:on_air/core/money/money.dart';
import 'package:on_air/features/listings/domain/property_details.dart';

/// A published apartment as the favorites list reads it.
PropertyDetails sampleFavoriteProperty(
  String id, {
  String title = 'شقة 3 غرف بإطلالة على البحر',
}) => PropertyDetails(
  id: id,
  title: title,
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
  ratingAvg: 4.6,
  reviewCount: 12,
  latestReviews: const [],
  termsVersion: 'test-v1',
);
