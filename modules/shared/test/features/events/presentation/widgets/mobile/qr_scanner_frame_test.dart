import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _scanning = 'Наведите камеру на QR-код автора встречи';
const _checking = 'Отмечаем участие…';

/// A runtime value, so the const constructor checks run at test time.
String _runtime(String value) => value;

/// A stand-in for the feature's camera view.
class _FakePreview extends StatelessWidget {
  const _FakePreview();

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.dsColors.tertiaryContainer);
}

Widget _scanner({
  QrScannerState state = QrScannerState.scanning,
  bool preview = false,
  double height = 640,
}) => SizedBox(
  height: height,
  child: QrScannerFrame(
    state: state,
    hint: state == QrScannerState.scanning ? _scanning : _checking,
    preview: preview ? const _FakePreview() : null,
  ),
);

/// The viewfinder: the painter of the frame stroke.
Finder get _frame => find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      widget.painter.runtimeType.toString() == '_FramePainter',
);

void main() {
  usePackageAssets();
  final light = DsTheme.light().colorScheme;

  testWidgets('scanning: opaque Scrim, square frame at most 344, hint', (
    tester,
  ) async {
    await pumpProduct(tester, _scanner(), width: 440);
    final fill = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(QrScannerFrame),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(fill.color, light.scrim);
    final frame = tester.getSize(_frame);
    expect(frame.width, frame.height);
    expect(frame.width, DsSize.qrScannerFrameMax);
    expect(find.text(_scanning), findsOneWidget);
    expect(find.byType(DsProgress), findsNothing);
    final hint = tester.widget<Text>(find.text(_scanning));
    expect(hint.style?.color, light.onInverseSurface);
    expect(
      tester.getRect(find.text(_scanning)).top,
      closeTo(tester.getRect(_frame).bottom + DsSpacing.spacing24, 1),
    );
  });

  testWidgets('checking: progress in the frame', (tester) async {
    await pumpProduct(
      tester,
      _scanner(state: QrScannerState.checking),
      width: 440,
    );
    expect(
      find.descendant(of: _frame, matching: find.byType(DsProgress)),
      findsOneWidget,
    );
    expect(find.text(_checking), findsOneWidget);
  });

  testWidgets('same colours in the dark app theme', (tester) async {
    await pumpProduct(tester, _scanner(), width: 440, dark: true);
    final hint = tester.widget<Text>(find.text(_scanning));
    expect(hint.style?.color, light.onInverseSurface);
  });

  testWidgets('with a preview: the preview fills, no opaque Scrim', (
    tester,
  ) async {
    await pumpProduct(tester, _scanner(preview: true), width: 440);
    expect(find.byType(_FakePreview), findsOneWidget);
    expect(
      tester.getSize(find.byType(_FakePreview)),
      tester.getSize(find.byType(QrScannerFrame)),
    );
    expect(
      find.descendant(
        of: find.byType(QrScannerFrame),
        matching: find.byWidgetPredicate(
          (widget) => widget is ColoredBox && widget.color == light.scrim,
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('semantics: hint is a live region, frame and progress silent', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(
      tester,
      _scanner(state: QrScannerState.checking),
      width: 440,
    );
    expect(
      tester.getSemantics(find.text(_checking)),
      isSemantics(label: _checking, isLiveRegion: true),
    );
    expect(find.bySemanticsLabel(RegExp('Loading|Загрузка')), findsNothing);
    handle.dispose();
  });

  testWidgets('the painter dims outside the frame only over a preview', (
    tester,
  ) async {
    Object? dimOf() {
      final painter = tester.widget<CustomPaint>(_frame).painter;
      // The painter is private: read its field dynamically.
      return (painter as dynamic).dim;
    }

    await pumpProduct(tester, _scanner(), width: 440);
    expect(dimOf(), isNull);
    await pumpProduct(tester, _scanner(preview: true), width: 440);
    expect(dimOf(), light.scrim.withValues(alpha: DsState.scannerScrim));
  });

  testWidgets('the progress uses the dark theme', (tester) async {
    await pumpProduct(
      tester,
      _scanner(state: QrScannerState.checking),
      width: 440,
    );
    final theme = Theme.of(tester.element(find.byType(DsProgress)));
    expect(theme.brightness, Brightness.dark);
  });

  testWidgets('360 high at text scale 2: the whole hint is visible', (
    tester,
  ) async {
    await pumpProduct(tester, _scanner(height: 360), width: 440, textScale: 2);
    expect(tester.takeException(), isNull);
    final box = tester.getRect(find.byType(QrScannerFrame));
    final hint = tester.getRect(find.text(_scanning));
    expect(hint.top, greaterThanOrEqualTo(box.top));
    expect(hint.bottom, lessThanOrEqualTo(box.bottom));
  });

  testWidgets('short screen: the frame shrinks, the hint stays', (
    tester,
  ) async {
    await pumpProduct(tester, _scanner(height: 360), width: 440);
    expect(tester.takeException(), isNull);
    final frame = tester.getSize(_frame);
    expect(frame.width, lessThan(DsSize.qrScannerFrameMax));
    expect(frame.width, frame.height);
    expect(find.text(_scanning), findsOneWidget);
  });

  testWidgets('RTL and 320 × 2: no overflow; empty hint asserts', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _scanner(),
      width: 440,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    await pumpProduct(tester, _scanner(), width: 320, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(
      () => QrScannerFrame(
        state: QrScannerState.scanning,
        hint: _runtime(''),
      ),
      throwsAssertionError,
    );
  });

  productGoldens(
    'qr_scanner_frame',
    () => Column(
      spacing: DsSpacing.spacing16,
      children: [
        _scanner(height: 480),
        _scanner(
          state: QrScannerState.checking,
          preview: true,
          height: 480,
        ),
      ],
    ),
  );
}
