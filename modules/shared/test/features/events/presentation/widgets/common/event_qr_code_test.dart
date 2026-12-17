import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/events/presentation/widgets/common/internal/qr_painter.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/pixel_probe.dart';
import '../../../../../support/product_harness.dart';

/// An opaque check-in token, as the backend would issue it.
const _token = 'kz1.ev_8f3a2c.3b9d71e04c';

void main() {
  usePackageAssets();
  final light = DsTheme.light().colorScheme;
  final code = find.byType(EventQrCode);

  QrPainter painter(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: code,
        matching: find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.painter is QrPainter,
        ),
      ),
    );
    final painter = paint.painter;
    if (painter is! QrPainter) throw StateError('no QR painter');
    return painter;
  }

  Color? plate(WidgetTester tester) =>
      (tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: code,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration)
          .color;

  final paint = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is QrPainter,
  );

  testWidgets('active: square light plate in both themes, M, centred', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await pumpProduct(
        tester,
        const EventQrCode(data: _token),
        dark: dark,
      );
      expect(tester.getSize(code), const Size.square(408));
      expect(plate(tester), light.surfaceContainerLowest);
      expect(painter(tester).color, light.onSurface);
      expect(painter(tester).data, _token);
      expect(
        painter(tester).image.errorCorrectLevel,
        QrErrorCorrectLevel.medium,
      );
    }
  });

  test('layout: whole device pixels, centred, quiet zone ≥ 4 modules', () {
    for (final (side, count, ratio) in [
      (408.0, 25, 1.0),
      (408.0, 33, 3.0),
      (320.0, 41, 2.0),
      (200.0, 57, 2.625),
    ]) {
      final size = Size.square(side);
      final (:module, :origin) = QrPainter.layout(size, count, ratio);
      final reason = '$side / $count @ $ratio';
      expect(
        (module * ratio - (module * ratio).round()).abs(),
        lessThan(1e-9),
        reason: reason,
      );
      final code = module * count;
      final quiet = origin.dx;
      expect(
        quiet,
        greaterThanOrEqualTo(4 * module - 1 / ratio),
        reason: reason,
      );
      expect(
        quiet,
        greaterThanOrEqualTo(
          code + 2 * DsSize.qrPlatePadding <= side
              ? DsSize.qrPlatePadding - 1 / ratio
              : 0,
        ),
        reason: reason,
      );
      expect((side - code - 2 * quiet).abs(), lessThanOrEqualTo(1 / ratio));
      expect(origin.dx, origin.dy);
    }
  });

  testWidgets('round trip: painted modules match qr for the data', (
    tester,
  ) async {
    await pumpProduct(tester, const EventQrCode(data: _token));
    final expected = encodeQr(_token);
    if (expected == null) fail('The token must encode');
    final probe = await PixelProbe.capture(tester);
    final rect = tester.getRect(paint);
    final count = expected.moduleCount;
    final (:module, :origin) = QrPainter.layout(rect.size, count, 1);
    var mismatches = 0;
    for (var row = 0; row < count; row++) {
      for (var col = 0; col < count; col++) {
        final centre =
            rect.topLeft +
            origin +
            Offset((col + 0.5) * module, (row + 0.5) * module);
        final dark =
            probe.at(centre).computeLuminance() <
            light.surfaceContainerLowest.computeLuminance() / 2;
        if (dark != expected.isDark(row, col)) mismatches++;
      }
    }
    expect(mismatches, 0);
    // The quiet zone stays empty.
    expect(
      probe.at(rect.topLeft + origin - Offset(module / 2, module / 2)),
      closeToColor(light.surfaceContainerLowest),
    );
  });

  testWidgets('isImage semantics when active and inactive', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, const EventQrCode(data: _token));
    expect(
      tester.getSemantics(
        find.bySemanticsLabel('QR-код встречи для отметки присутствия'),
      ),
      isSemantics(isImage: true),
    );
    await pumpProduct(
      tester,
      const EventQrCode(data: _token, state: QrCodeState.inactive),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('QR-код неактивен')),
      isSemantics(isImage: true),
    );
    expect(painter(tester).color, light.outlineVariant);
    handle.dispose();
  });

  testWidgets('loading: empty data is allowed, skeleton, announced', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(
      tester,
      const EventQrCode(data: '', state: QrCodeState.loading),
    );
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('QR-код загружается'), findsOneWidget);
    expect(find.byType(DsSkeleton), findsOneWidget);
    expect(paint, findsNothing);
    handle.dispose();
  });

  test('empty data outside loading asserts', () {
    expect(() => EventQrCode(data: _runtimeEmpty()), throwsAssertionError);
  });

  test('too long data: the encoder returns null without asserting', () {
    // The release path: no modules, announced as inactive.
    expect(encodeQr('x' * 8000), isNull);
    expect(encodeQr(''), isNull);
    expect(encodeQr(_token), isNotNull);
  });

  testWidgets('too long data asserts in debug', (tester) async {
    await pumpProduct(tester, EventQrCode(data: 'x' * 8000));
    // The assertion (and the error widget it leaves in tests) is reported.
    expect(tester.takeException(), isNotNull);
  });

  testWidgets('a new data re-encodes; the same data keeps the code', (
    tester,
  ) async {
    await pumpProduct(tester, const EventQrCode(data: _token));
    final first = painter(tester).image;
    await pumpProduct(
      tester,
      const EventQrCode(data: _token, state: QrCodeState.inactive),
    );
    expect(identical(painter(tester).image, first), isTrue);
    await pumpProduct(tester, const EventQrCode(data: 'kz1.other'));
    expect(identical(painter(tester).image, first), isFalse);
    expect(painter(tester).data, 'kz1.other');
  });

  testWidgets('unbounded width takes 408; 320 × 2 stays square', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      const EventQrCode(data: _token),
      width: null,
    );
    expect(tester.getSize(code), const Size.square(408));
    await pumpProduct(
      tester,
      const EventQrCode(data: _token),
      width: 320,
      textScale: 2,
    );
    expect(tester.getSize(code), const Size.square(320));
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'event_qr_code',
    () => const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing16,
      children: [
        EventQrCode(data: _token),
        EventQrCode(data: _token, state: QrCodeState.inactive),
        EventQrCode(data: '', state: QrCodeState.loading),
      ],
    ),
  );
}

/// An empty string the compiler cannot fold, so asserts run at runtime.
String _runtimeEmpty() => List.filled(0, 'x').join();
