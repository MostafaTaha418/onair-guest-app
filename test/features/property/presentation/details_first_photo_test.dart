import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/design_system/components/property_card.dart';
import 'package:on_air/features/property/presentation/widgets/property_gallery_header.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

import '../../../helpers/mock_app.dart';
import '../../../helpers/pump_until_found.dart';

/// 008 T049 (§12.1): the first photo of the details screen is the card's
/// already decoded image, so no frame of the opening shows a blank box.
void main() {
  late Directory images;
  setUpAll(() {
    // The photos ask for a cache directory before anything else.
    images = Directory.systemTemp.createTempSync('on_air_first_photo');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => images.path,
        );
  });
  tearDownAll(() {
    if (images.existsSync()) images.deleteSync(recursive: true);
  });

  testWidgets('opening details keeps the card’s photo on every frame', (
    tester,
  ) async {
    pinHostTestView(
      tester,
      physicalSize: const Size(720, 1560),
      devicePixelRatio: 2,
    );
    addTearDown(PaintingBinding.instance.imageCache.clear);
    await bootMockApp(tester);
    final l10n = lookupAppLocalizations(const Locale('ar'));
    await tester.tap(find.byKey(const ValueKey('home-search-box')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.searchAction));
    await pumpUntilFound(tester, find.byType(PropertyCard));
    await tester.pumpAndSettle();

    final card = find.byType(PropertyCard).first;
    final shown = tester.widget<CachedNetworkImage>(
      find.descendant(of: card, matching: find.byType(CachedNetworkImage)),
    );
    final key = await ResizeImage.resizeIfNeeded(
      shown.memCacheWidth,
      null,
      CachedNetworkImageProvider(shown.imageUrl),
    ).obtainKey(ImageConfiguration.empty);

    // The card's photo has been decoded: the mock URL never resolves, so a
    // picture is put in the cache under the card's own key.
    final picture = (await tester.runAsync(
      () => createTestImage(width: 16, height: 11),
    ))!;
    PaintingBinding.instance.imageCache
      ..evict(key)
      ..putIfAbsent(
        key,
        () => OneFrameImageStreamCompleter(
          Future.value(ImageInfo(image: picture)),
        ),
      );
    await tester.pump();

    final photo = find.byWidgetPredicate(
      (widget) =>
          widget is CachedNetworkImage && widget.imageUrl == shown.imageUrl,
    );
    void expectPhotoPainted(String frame) {
      expect(photo, findsWidgets, reason: frame);
      for (final element in photo.evaluate()) {
        final widget = element.widget as CachedNetworkImage;
        expect(
          widget.memCacheWidth,
          shown.memCacheWidth,
          reason: '$frame: another decode width is another cache entry',
        );
        final painted = tester.widgetList<RawImage>(
          find.descendant(
            of: find.byElementPredicate((it) => identical(it, element)),
            matching: find.byType(RawImage),
          ),
        );
        expect(
          painted.where((raw) => raw.image != null),
          isNotEmpty,
          reason: '$frame: a placeholder is showing',
        );
      }
    }

    await tester.tap(card);
    // The route transition, the Hero flight, and the loading → ready swap.
    for (var frame = 0; frame < 80; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expectPhotoPainted('frame $frame');
    }
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(PropertyGalleryHeader), matching: photo),
      findsOneWidget,
    );
    expectPhotoPainted('settled');
  });
}
