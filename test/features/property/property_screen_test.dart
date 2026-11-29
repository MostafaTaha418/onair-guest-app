import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:on_air/app/router/routes.dart';
import 'package:on_air/core/cache/json_file_cache.dart';
import 'package:on_air/core/connectivity/connectivity_cubit.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/core/money/money.dart';
import 'package:on_air/core/share/share_service.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/core/time/date_only.dart';
import 'package:on_air/core/time/date_only_formatter.dart';
import 'package:on_air/core/time/stay_range.dart';
import 'package:on_air/design_system/components/on_air_primary_button.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/features/auth/domain/account_enums.dart';
import 'package:on_air/features/auth/domain/guest_account.dart';
import 'package:on_air/features/auth/presentation/auth_cubit.dart';
import 'package:on_air/features/favorites/data/memory_favorites_repository.dart';
import 'package:on_air/features/favorites/domain/favorites_repository.dart';
import 'package:on_air/features/favorites/presentation/favorites_cubit.dart';
import 'package:on_air/features/listings/data/reference_data_cache.dart';
import 'package:on_air/features/listings/domain/approved_review.dart';
import 'package:on_air/features/listings/domain/listing_image.dart';
import 'package:on_air/features/listings/domain/listings_repository.dart';
import 'package:on_air/features/listings/domain/property_details.dart';
import 'package:on_air/features/listings/domain/reference_data.dart';
import 'package:on_air/features/property/presentation/property_cubit.dart';
import 'package:on_air/features/property/presentation/property_screen.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_connectivity.dart';
import '../../helpers/fake_listings_repository.dart';
import '../../helpers/fake_share_service.dart';
import '../../helpers/gated_favorites_repository.dart';

void main() {
  late FakeListingsRepository listings;
  late FakeConnectivity connectivity;
  late FakeAuthRepository auth;
  Map<String, String>? bookingQuery;
  var bookingOpenCount = 0;

  setUpAll(() async {
    await initializeDateFormatting('ar');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    listings = FakeListingsRepository();
    connectivity = FakeConnectivity();
    auth = FakeAuthRepository();
    bookingQuery = null;
    bookingOpenCount = 0;
  });

  tearDown(() {
    connectivity.dispose();
    unawaited(auth.dispose());
  });

  final l10n = lookupAppLocalizations(const Locale('ar'));

  PropertyDetails details({String? addressText = 'شارع 90، عمارة 12'}) =>
      PropertyDetails(
        id: 'p1',
        title: 'شقة 3 غرف بإطلالة',
        description: 'وصف طويل ' * 12,
        propertyType: 'apartment',
        areaName: 'التجمع الخامس',
        cityName: 'القاهرة الجديدة',
        governorateName: 'القاهرة',
        addressText: addressText,
        images: const [
          ListingImage(variants: []),
          ListingImage(variants: []),
        ],
        bedrooms: 3,
        bathrooms: 2,
        maxGuests: 6,
        areaSqm: 160,
        amenities: const [
          Amenity(key: 'wifi', label: 'واي فاي', icon: 'wifi'),
          Amenity(key: 'ac', label: 'تكييف', icon: 'ac'),
        ],
        rules: const StayRules(
          checkInTime: '14:00',
          checkOutTime: '12:00',
          visitorsAllowed: true,
          maxVisitors: 2,
          houseRules: 'ممنوع التدخين',
        ),
        policy: const PolicySummary(
          depositType: DepositType.percent,
          depositPercentBp: 2500,
          depositAmount: null,
          freeCancellationHours: 72,
        ),
        nightlyPrice: Money(150000),
        ratingAvg: 4.6,
        reviewCount: 12,
        latestReviews: [
          ApprovedReview(
            id: 'r1',
            rating: 5,
            comment: 'ممتازة',
            createdOn: DateOnly(2026, 9, 14),
            reviewerShortName: 'أحمد م.',
          ),
        ],
        termsVersion: 't1',
      );

  Future<void> pumpProperty(
    WidgetTester tester, {
    required bool signedIn,
    Map<String, String> query = const {},
    double height = 3000,
    FakeShareService? shareService,
    FavoritesRepository? favoritesRepository,
    double width = 400,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: Uri(
        path: '/property/p1',
        queryParameters: query.isEmpty ? null : query,
      ).toString(),
      routes: [
        GoRoute(
          path: '/property/:id',
          builder: (context, state) {
            final q = state.uri.queryParameters;
            return BlocProvider<PropertyCubit>(
              create: (context) {
                final cubit = PropertyCubit(
                  repo: listings,
                  connectivity: context.read<ConnectivityCubit>(),
                  propertyId: state.pathParameters['id']!,
                  initialStay: StayRange.tryCreate(
                    DateOnly.tryParse(q['checkIn']),
                    DateOnly.tryParse(q['checkOut']),
                    DateOnly(2026, 11, 1),
                  ),
                  initialGuests: int.tryParse(q['guests'] ?? ''),
                );
                unawaited(cubit.load());
                return cubit;
              },
              child: PropertyScreen(propertyId: state.pathParameters['id']!),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.bookingEntryPattern,
          builder: (_, state) {
            bookingOpenCount++;
            bookingQuery = state.uri.queryParameters;
            return const Text('booking-stub');
          },
        ),
        GoRoute(
          path: AppRoutes.supportNew,
          builder: (_, _) => const Text('support-stub'),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, _) => const Text('login-stub'),
        ),
      ],
    );
    // The account must exist before the cubit's session restore reads it.
    if (signedIn) {
      auth.account = GuestAccount(
        status: AccountStatus.active,
        id: 'guest',
        phone: '+201012345678',
        phoneVerified: true,
        fullName: 'زائر',
        acceptedTermsVersion: 'v1',
        acceptedTermsAt: DateTime.utc(2026),
      );
    }
    final authCubit = AuthCubit(auth);
    unawaited(authCubit.restore());
    addTearDown(authCubit.close);
    // Its own listings fake, so the favorites load never takes the
    // screen's queued responses.
    final favoritesCubit = FavoritesCubit(
      repository: favoritesRepository ?? MemoryFavoritesRepository(),
      listings: FakeListingsRepository(),
      auth: authCubit,
    );
    addTearDown(favoritesCubit.close);
    final cacheDirectory = Directory.systemTemp.createTempSync(
      'on_air_property_test',
    );
    addTearDown(() => cacheDirectory.deleteSync(recursive: true));
    final cache = JsonFileCache(
      directory: cacheDirectory,
      fileName: 'discovery_cache.json',
      schema: 1,
    );
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<ListingsRepository>.value(value: listings),
          RepositoryProvider<JsonFileCache>.value(value: cache),
          RepositoryProvider<ReferenceDataCache>.value(
            value: ReferenceDataCache(listings, cache),
          ),
          RepositoryProvider<ShareService>.value(
            value: shareService ?? FakeShareService(),
          ),
          RepositoryProvider<ShareLinks>.value(
            value: const ShareLinks(linkDomain: 'on-air.website'),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<FavoritesCubit>.value(value: favoritesCubit),
            BlocProvider<ConnectivityCubit>.value(
              value: connectivity.createCubit(),
            ),
          ],
          child: MaterialApp.router(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: OnAirTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
    // Let the auth restore and the property load settle; the loading
    // skeletons animate, so pumpAndSettle never finishes.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('the ready state shows every section title', (tester) async {
    listings.propertyResponses.add(details());
    await pumpProperty(tester, signedIn: false);

    expect(find.text(l10n.propertyDescription), findsOneWidget);
    expect(find.text(l10n.propertyAmenities), findsOneWidget);
    expect(find.text(l10n.propertyLocation), findsOneWidget);
    expect(find.text(l10n.propertyRules), findsOneWidget);
    expect(find.text(l10n.propertyPolicy), findsOneWidget);
    expect(find.text(l10n.propertyAvailability), findsOneWidget);
    expect(find.text(l10n.propertyReviews), findsOneWidget);
  });

  testWidgets(
    'only the final nightly price appears in the header and bar (AC-010)',
    (tester) async {
      listings.propertyResponses.add(details());
      await pumpProperty(tester, signedIn: false);

      expect(find.textContaining('EGP'), findsNWidgets(2));
    },
  );

  testWidgets('rapid booking taps open one booking route', (tester) async {
    listings.propertyResponses.add(details());
    await pumpProperty(tester, signedIn: true);
    await tester.tap(find.text(l10n.bookNow));
    await tester.tap(find.text(l10n.bookNow));
    await tester.pump();
    expect(bookingOpenCount, 1);
  });

  testWidgets('the address row is hidden when addressText is null', (
    tester,
  ) async {
    listings.propertyResponses.add(details(addressText: null));
    await pumpProperty(tester, signedIn: false);

    expect(find.text(l10n.propertyLocation), findsOneWidget);
    expect(find.text('شارع 90، عمارة 12'), findsNothing);
  });

  testWidgets('no owner contact anywhere (AC-047)', (tester) async {
    listings.propertyResponses.add(details());
    await pumpProperty(tester, signedIn: false);

    expect(find.textContaining('المالك'), findsNothing);
    expect(find.textContaining(RegExp(r'\+?\d[\d\s-]{8,}')), findsNothing);
  });

  testWidgets('signed-in «احجز الآن» pushes the booking entry with terms', (
    tester,
  ) async {
    listings.propertyResponses.add(details());
    await pumpProperty(
      tester,
      signedIn: true,
      query: {
        'checkIn': '2026-11-20',
        'checkOut': '2026-11-23',
        'guests': '4',
      },
    );

    await tester.tap(find.text(l10n.bookNow));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('booking-stub'), findsOneWidget);
    expect(bookingQuery, isNotNull);
    expect(bookingQuery!['terms'], 't1');
    expect(bookingQuery!['guests'], '4');
    // The stay is picked on the dates screen, never carried in the URL.
    expect(bookingQuery!.containsKey('checkIn'), isFalse);
    expect(bookingQuery!.containsKey('checkOut'), isFalse);
  });

  testWidgets('«احجز الآن» is disabled offline', (tester) async {
    listings.propertyResponses.add(details());
    await pumpProperty(tester, signedIn: true);
    connectivity.goOffline();
    await tester.pump(const Duration(milliseconds: 100));

    final button = tester.widget<OnAirPrimaryButton>(
      find.widgetWithText(OnAirPrimaryButton, l10n.bookNow),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('NOT_FOUND shows the not-available content', (tester) async {
    listings.propertyResponses.add(
      AppFailure(ErrorMapper.fromCode('NOT_FOUND')),
    );
    await pumpProperty(tester, signedIn: false);

    expect(find.text(l10n.notAvailable), findsOneWidget);
  });

  /// Walks the calendar (it opens on the real current month) to [target]'s
  /// month.
  Future<void> gotoMonth(
    WidgetTester tester,
    AppLocalizations l10n,
    DateOnly target,
  ) async {
    final today = CairoTime.today();
    var displayed = DateOnly(today.year, today.month, 1);
    while (displayed.year != target.year || displayed.month != target.month) {
      await tester.tap(find.byTooltip(l10n.calendarNextMonth));
      await tester.pump();
      final shifted = displayed.addDays(32);
      displayed = DateOnly(shifted.year, shifted.month, 1);
    }
  }

  /// The 10th/11th of next month: always future relative to the real Cairo
  /// clock, always inside one month, so the picks never expire or straddle
  /// a month edge.
  (DateOnly, DateOnly) nextMonthPicks() {
    final today = CairoTime.today();
    final shifted = DateOnly(today.year, today.month, 1).addDays(32);
    final checkIn = DateOnly(shifted.year, shifted.month, 10);
    return (checkIn, checkIn.addDays(1));
  }

  testWidgets(
    'the availability calendar is read-only: tapping a day selects nothing',
    (tester) async {
      listings.propertyResponses.add(details());
      await pumpProperty(tester, signedIn: false);

      final (checkIn, _) = nextMonthPicks();
      await gotoMonth(tester, l10n, checkIn);
      await tester.tap(find.text('${checkIn.day}'));
      await tester.pump();

      // No picking here: no confirm button, no selection copy, and the
      // bottom-bar caption stays on the nightly price.
      expect(find.text(l10n.calendarConfirm), findsNothing);
      expect(
        find.textContaining(DateOnlyFormatter.dayMonth(checkIn)),
        findsNothing,
      );
    },
  );

  testWidgets('a visitor «احجز الآن» goes to sign-in', (tester) async {
    listings.propertyResponses.add(details());
    await pumpProperty(tester, signedIn: false);

    await tester.tap(find.text(l10n.bookNow));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('login-stub'), findsOneWidget);
  });

  testWidgets('«تواصل مع OnAir» signed in pushes support', (tester) async {
    listings.propertyResponses.add(details());
    await pumpProperty(tester, signedIn: true);

    await tester.tap(find.text(l10n.propertyContactOnAir));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('support-stub'), findsOneWidget);
  });

  testWidgets('share shares the title and the bare property link', (
    tester,
  ) async {
    listings.propertyResponses.add(details());
    final share = FakeShareService();
    await pumpProperty(tester, signedIn: true, shareService: share);

    await tester.tap(find.byTooltip(l10n.propertyShare));
    await tester.pump();

    expect(share.shared, [
      'شقة 3 غرف بإطلالة\nhttps://on-air.website/property/p1',
    ]);
  });

  IconButton heart(WidgetTester tester, String tooltip) => tester.widget(
    find.ancestor(
      of: find.byTooltip(tooltip),
      matching: find.byType(IconButton),
    ),
  );

  testWidgets('the heart saves and removes at once (FR-001)', (tester) async {
    listings.propertyResponses.add(details());
    final favorites = GatedFavoritesRepository([]);
    await pumpProperty(tester, signedIn: true, favoritesRepository: favorites);

    await tester.tap(find.byTooltip(l10n.favoriteAdd));
    await tester.pump();
    // Filled before the server answers, and locked until it does.
    expect(heart(tester, l10n.favoriteRemove).onPressed, isNull);
    favorites.succeed('p1');
    await tester.pump();

    await tester.tap(find.byTooltip(l10n.favoriteRemove));
    await tester.pump();
    expect(find.byTooltip(l10n.favoriteAdd), findsOneWidget);
    favorites.succeed('p1');
    await tester.pump();
    expect(favorites.calls, ['add p1', 'remove p1']);
  });

  testWidgets('a saved apartment opens with a filled heart', (tester) async {
    listings.propertyResponses.add(details());
    await pumpProperty(
      tester,
      signedIn: true,
      favoritesRepository: GatedFavoritesRepository(['p1']),
    );

    expect(find.byTooltip(l10n.favoriteRemove), findsOneWidget);
  });

  testWidgets('a failed save empties the heart and says so', (tester) async {
    listings.propertyResponses.add(details());
    final favorites = GatedFavoritesRepository([]);
    await pumpProperty(tester, signedIn: true, favoritesRepository: favorites);

    await tester.tap(find.byTooltip(l10n.favoriteAdd));
    await tester.pump();
    favorites.fail('p1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byTooltip(l10n.favoriteAdd), findsOneWidget);
    expect(find.text(l10n.favoriteSaveFailed), findsOneWidget);
  });

  testWidgets('rapid visitor heart taps open sign-in once', (tester) async {
    listings.propertyResponses.add(details());
    final favorites = GatedFavoritesRepository([]);
    await pumpProperty(
      tester,
      signedIn: false,
      favoritesRepository: favorites,
    );

    await tester.tap(find.byTooltip(l10n.favoriteAdd));
    await tester.tap(find.byTooltip(l10n.favoriteAdd));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('login-stub', skipOffstage: false), findsOneWidget);
    expect(favorites.calls, isEmpty);
  });

  testWidgets('back, share and the heart fit a narrow screen', (tester) async {
    listings.propertyResponses.add(details());
    await pumpProperty(tester, signedIn: true, width: 320);

    // The whole button, including the padding around its 40 dp circle.
    Rect button(String tooltip) => tester.getRect(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      ),
    );
    final shareBox = button(l10n.propertyShare);
    final heartBox = button(l10n.favoriteAdd);
    expect(heartBox.width, greaterThanOrEqualTo(48));
    expect(heartBox.height, greaterThanOrEqualTo(48));
    expect(heartBox.overlaps(shareBox), isFalse);
    expect(heartBox.left, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('share is disabled offline', (tester) async {
    listings.propertyResponses.add(details());
    final share = FakeShareService();
    await pumpProperty(tester, signedIn: true, shareService: share);
    connectivity.goOffline();
    await tester.pump(const Duration(milliseconds: 100));

    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, AppIcons.shareOutlined),
    );
    expect(button.onPressed, isNull);
    expect(share.shared, isEmpty);
  });
}
