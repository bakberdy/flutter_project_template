import 'dart:convert';

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/overlays/internal/ds_image_viewer_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_illustration.dart';
import '../pickers/picker_harness.dart' show expectFocusReturns;
import 'overlay_harness.dart';

/// A valid 1 × 1 PNG.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

/// Bytes no codec can decode.
final _broken = Uint8List.fromList(const [0, 1, 2, 3]);

/// A fresh failing provider: a failed image is not served from the cache.
MemoryImage _brokenImage() => MemoryImage(Uint8List.fromList(_broken));

/// One provider for every photo: once decoded, the other pages show it
/// from the image cache at once.
final _photo = MemoryImage(_pixel);

List<DsGalleryImage> _photos(int count) => [
  for (var i = 0; i < count; i++)
    DsGalleryImage(
      image: _photo,
      alt: 'Фото ${i + 1}',
      caption: i == 0 ? 'Подпись' : null,
    ),
];

/// Lets image codecs run outside the fake clock, then rebuilds.
Future<void> _settleImages(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(Durations.short4));
    await tester.pump();
  }
}

Future<void> _pumpInline(
  WidgetTester tester,
  List<DsGalleryImage> images, {
  bool reducedMotion = false,
  DsImageViewerType type = DsImageViewerType.mobile,
  VoidCallback? onClose,
  ValueChanged<int>? onPageChanged,
  double width = 440,
  double textScale = 1,
  int initialIndex = 0,
  String? title = 'Фотографии встречи',
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      locale: const Locale('en'),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reducedMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: app ?? const SizedBox.shrink(),
      ),
      home: DsImageViewer(
        errorIllustration: fakeIllustration,
        images: images,
        title: title,
        initialIndex: initialIndex,
        type: type,
        onClose: onClose,
        onPageChanged: onPageChanged,
      ),
    ),
  );
  await _settleImages(tester);
}

double _scale(WidgetTester tester) => tester
    .widget<Transform>(
      find
          .descendant(
            of: find.byType(DsImageViewerPage).first,
            matching: find.byType(Transform),
          )
          .first,
    )
    .transform
    .getMaxScaleOnAxis();

Future<void> _doubleTap(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.pump(kDoubleTapMinTime);
  await tester.tapAt(at);
  await tester.pumpAndSettle();
}

void main() {
  useFakeIllustration();

  group('DsImageViewer', () {
    testWidgets('Figma: header, viewport, caption, controls; arrows move', (
      tester,
    ) async {
      final pages = <int>[];
      var closed = false;
      await _pumpInline(
        tester,
        _photos(3),
        onClose: () => closed = true,
        onPageChanged: pages.add,
      );
      expect(find.text('Фотографии встречи'), findsOneWidget);
      expect(find.text('1 of 3'), findsOneWidget);
      expect(find.text('Подпись'), findsOneWidget);
      final viewport = tester.getRect(find.byType(PageView));
      expect(viewport.left, 16);
      expect(viewport.width, 440 - 32);
      await tester.tap(find.bySemanticsLabel('Next image'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 3'), findsOneWidget);
      expect(find.text('Подпись'), findsNothing);
      expect(pages, [1]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('3 of 3'), findsOneWidget);
      final next = tester.widget<DsIconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is DsIconButton && widget.semanticLabel == 'Next image',
        ),
      );
      expect(next.onPressed, isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('2 of 3'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      expect(closed, isTrue);
    });

    testWidgets('the page follows a swipe; a zoomed image pans instead', (
      tester,
    ) async {
      await _pumpInline(tester, _photos(3));
      final viewport = find.byType(PageView);
      // Mid-drag the next image is already partly on screen.
      final gesture = await tester.startGesture(tester.getCenter(viewport));
      await gesture.moveBy(const Offset(-40, 0));
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      expect(find.byType(DsImageViewerPage), findsNWidgets(2));
      await gesture.moveBy(const Offset(-200, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('2 of 3'), findsOneWidget);
      await tester.fling(viewport, const Offset(200, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('1 of 3'), findsOneWidget);
      // Double tap zooms in at the point; a drag then pans the image.
      final center = tester.getCenter(viewport);
      await _doubleTap(tester, center);
      expect(_scale(tester), DsSize.imageViewerZoom);
      await tester.fling(viewport, const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('1 of 3'), findsOneWidget);
      // A second double tap zooms back out and swiping works again.
      await _doubleTap(tester, center);
      expect(_scale(tester), 1);
      await tester.fling(viewport, const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('2 of 3'), findsOneWidget);
    });

    testWidgets('a pinch zooms between 1× and 4×', (tester) async {
      await _pumpInline(tester, _photos(1));
      final center = tester.getCenter(find.byType(PageView));
      final first = await tester.startGesture(center - const Offset(20, 0));
      final second = await tester.startGesture(
        center + const Offset(20, 0),
        pointer: 7,
      );
      await first.moveBy(const Offset(-200, 0));
      await second.moveBy(const Offset(200, 0));
      await tester.pump();
      expect(_scale(tester), DsSize.imageViewerMaxZoom);
      await first.moveBy(const Offset(200, 0));
      await second.moveBy(const Offset(-200, 0));
      await tester.pump();
      expect(_scale(tester), 1);
      await first.up();
      await second.up();
      await tester.pump(kDoubleTapTimeout);
    });

    testWidgets('no zoom while the image loads or after it fails', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: DsTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
          ],
          supportedLocales: DesignSystemLocalizations.supportedLocales,
          home: DsImageViewer(
            errorIllustration: fakeIllustration,
            images: [DsGalleryImage(image: _brokenImage())],
          ),
        ),
      );
      final center = tester.getCenter(find.byType(PageView));
      await tester.tapAt(center);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 400));
      expect(_scale(tester), 1);
      await _settleImages(tester);
      expect(find.byType(DsStateView), findsOneWidget);
      await tester.tapAt(center);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 400));
      expect(_scale(tester), 1);
    });

    testWidgets('initialIndex opens at 3 of 3; out of range is clamped', (
      tester,
    ) async {
      await _pumpInline(tester, _photos(3), initialIndex: 2);
      expect(find.text('3 of 3'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpInline(tester, _photos(3), initialIndex: 9);
      expect(find.text('3 of 3'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpInline(tester, _photos(3), initialIndex: -4);
      expect(find.text('1 of 3'), findsOneWidget);
    });

    testWidgets('a shorter list moves to its last image', (tester) async {
      await _pumpInline(tester, _photos(3), initialIndex: 2);
      await _pumpInline(tester, _photos(2), initialIndex: 2);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('2 of 2'), findsOneWidget);
    });

    testWidgets('inline without onClose: no Close; unnamed viewer is named '
        'by the alt or the counter', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpInline(tester, _photos(2), title: null);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      final node = tester.getSemantics(find.byType(DsImageViewer));
      expect(node.label, 'Фото 1');
      expect(node.flagsCollection.namesRoute, isTrue);
      await _pumpInline(tester, [
        DsGalleryImage(image: _photo),
        DsGalleryImage(image: _photo),
      ], title: null);
      expect(
        tester.getSemantics(find.byType(DsImageViewer)).label,
        '1 of 2',
      );
      semantics.dispose();
    });

    testWidgets('a single image has no controls; the counter is announced', (
      tester,
    ) async {
      await _pumpInline(tester, _photos(1), onClose: () {});
      expect(find.text('1 of 1'), findsNothing);
      expect(find.byType(DsIconButton), findsOneWidget); // Close only
      await _pumpInline(tester, _photos(2));
      final counter = find.ancestor(
        of: find.text('1 of 2'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.liveRegion ?? false),
        ),
      );
      expect(counter, findsOneWidget);
    });

    testWidgets('Loading: progress and label until decoded; Error: '
        'StateView', (tester) async {
      tester.view.physicalSize = const Size(440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: DsTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
          ],
          supportedLocales: DesignSystemLocalizations.supportedLocales,
          home: DsImageViewer(
            errorIllustration: fakeIllustration,
            images: [
              DsGalleryImage(image: _brokenImage()),
            ],
          ),
        ),
      );
      expect(find.text('Loading photo…'), findsOneWidget);
      expect(find.byType(DsProgress), findsOneWidget);
      await _settleImages(tester);
      expect(find.byType(DsStateView), findsOneWidget);
      expect(find.text("Couldn't load image"), findsOneWidget);
      expect(
        find.text('Check your internet connection and open the photo again.'),
        findsOneWidget,
      );
    });

    testWidgets('reduced motion: pages and zoom change without animation', (
      tester,
    ) async {
      await _pumpInline(tester, _photos(3), reducedMotion: true);
      await tester.tap(find.bySemanticsLabel('Next image'));
      await tester.pump();
      expect(find.text('2 of 3'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      // The new page turns zoomable once its frame is shown.
      await tester.pump();
      final center = tester.getCenter(find.byType(PageView));
      await tester.tapAt(center);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(center);
      await tester.pump();
      expect(_scale(tester), DsSize.imageViewerZoom);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(kDoubleTapTimeout);
    });

    testWidgets('Desktop: panel padding 24, headline title', (tester) async {
      await _pumpInline(
        tester,
        _photos(2),
        type: DsImageViewerType.desktop,
        width: 1280,
      );
      final title = tester.widget<Text>(find.text('Фотографии встречи'));
      expect(
        title.style?.fontSize,
        DsTheme.light().textTheme.headlineSmall?.fontSize,
      );
      expect(tester.getRect(find.byType(PageView)).left, 24);
    });

    for (final width in [320.0, 1440.0]) {
      testWidgets('no overflow at $width, text scale 2', (tester) async {
        await _pumpInline(tester, _photos(3), width: width, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('DsImageViewer.show', () {
    testWidgets('390: full screen; Close ends the future', (tester) async {
      var closed = false;
      await pumpOverlayHost(tester, (context) async {
        await DsImageViewer.show(
          context,
          errorIllustration: fakeIllustration,
          images: _photos(2),
          title: 'Аватар',
        );
        closed = true;
      });
      await openOverlay(tester);
      await _settleImages(tester);
      expect(
        tester.getSize(find.byType(DsImageViewer)),
        const Size(390, 800),
      );
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(find.byType(DsImageViewer), findsNothing);
    });

    testWidgets('1280: panel at most 1040 wide; keys reach it', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => DsImageViewer.show(
          context,
          errorIllustration: fakeIllustration,
          images: _photos(2),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      await _settleImages(tester);
      final viewer = tester.getRect(find.byType(DsImageViewer));
      expect(viewer.width, DsSize.imageViewerMaxWidth);
      expect(viewer.height, 800 - 48);
      expect(
        tester.widget<DsImageViewer>(find.byType(DsImageViewer)).type,
        DsImageViewerType.desktop,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('2 of 2'), findsOneWidget);
      // A tap on the scrim closes it.
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.byType(DsImageViewer), findsNothing);
    });

    testWidgets('resizing across 840 switches the layout and keeps the '
        'image', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsImageViewer.show(
          context,
          errorIllustration: fakeIllustration,
          images: _photos(3),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      await _settleImages(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(390, 800);
      await tester.pumpAndSettle();
      expect(
        tester.widget<DsImageViewer>(find.byType(DsImageViewer)).type,
        DsImageViewerType.mobile,
      );
      expect(
        tester.getSize(find.byType(DsImageViewer)),
        const Size(390, 800),
      );
      expect(find.text('2 of 3'), findsOneWidget);
    });

    testWidgets('Escape closes it and focus returns to the opener', (
      tester,
    ) async {
      for (final width in [390.0, 1280.0]) {
        await expectFocusReturns(
          tester,
          (context) => DsImageViewer.show(
            context,
            errorIllustration: fakeIllustration,
            images: _photos(1),
          ),
          width: width,
        );
      }
    });

    testWidgets('an empty list opens nothing', (tester) async {
      var done = false;
      await pumpOverlayHost(tester, (context) async {
        await DsImageViewer.show(
          context,
          errorIllustration: fakeIllustration,
          images: const [],
        );
        done = true;
      });
      await openOverlay(tester);
      expect(done, isTrue);
      expect(find.byType(DsImageViewer), findsNothing);
    });
  });
}
