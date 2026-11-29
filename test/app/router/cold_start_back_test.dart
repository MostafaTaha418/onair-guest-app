import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/app/router/incoming_links.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/features/home/presentation/home_screen.dart';
import 'package:on_air/features/listings/domain/property_details.dart';

import '../../helpers/fake_listings_repository.dart';
import '../test_app_harness.dart';

final class _LinkSource implements UriLinkSource {
  _LinkSource(this.initialLink);

  final Uri initialLink;
  final controller = StreamController<Uri>.broadcast();

  @override
  Future<Uri?> getInitialLink() async => initialLink;

  @override
  Stream<Uri> get uriLinks => controller.stream;
}

/// The app opened by a link while it was closed (008): back must lead Home.
void main() {
  const link =
      'https://on-air.website/property/550e8400-e29b-41d4-a716-446655440000';

  Future<void> coldStart(
    WidgetTester tester, {
    required bool platformRoute,
    required bool available,
  }) async {
    // Android also hands the link to Flutter as the initial route.
    if (platformRoute) {
      tester.platformDispatcher.defaultRouteNameTestValue = link;
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    }
    final source = _LinkSource(Uri.parse(link));
    addTearDown(source.controller.close);
    final listings = FakeListingsRepository();
    if (!available) {
      for (var call = 0; call < 3; call++) {
        // The answer arrives later, so the loading skeleton shows first.
        listings.propertyResponses.add(
          Future<PropertyDetails>.delayed(
            const Duration(milliseconds: 300),
            () => throw AppFailure(ErrorMapper.fromCode('NOT_FOUND')),
          )..ignore(),
        );
      }
    }
    await pumpVisitorAppWithLinks(
      tester,
      uriLinkSource: source,
      linkDomain: 'on-air.website',
      listingsRepository: listings,
      restoreDelay: const Duration(milliseconds: 800),
    );
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final platformRoute in [false, true]) {
    for (final available in [true, false]) {
      testWidgets(
        'cold start on a ${available ? 'listing' : 'missing listing'} '
        '(platform route: $platformRoute) leads back Home',
        (tester) async {
          await coldStart(
            tester,
            platformRoute: platformRoute,
            available: available,
          );

          expect(
            find.byTooltip('رجوع'),
            findsOneWidget,
            reason: 'a back button',
          );
          expect(await tester.binding.handlePopRoute(), isTrue);
          await tester.pumpAndSettle();

          expect(find.byType(HomeScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
