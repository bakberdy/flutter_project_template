import 'package:design_system/design_system.dart';
import 'package:design_system/src/desktop/layout/internal/ds_resize_handle.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

const _leadingKey = Key('leading');
const _trailingKey = Key('trailing');

Widget _pane({
  DsSplitPaneRatio ratio = DsSplitPaneRatio.leftWide,
  List<double>? ratios,
  double? width = 900,
  double? height = 360,
  double minLeading = DsSize.splitPaneMinPane,
  Widget leading = const SizedBox(key: _leadingKey, height: 120),
  Widget trailing = const SizedBox(key: _trailingKey, height: 80),
}) => SizedBox(
  width: width,
  height: height,
  child: DsSplitPane(
    ratio: ratio,
    minLeadingWidth: minLeading,
    onRatioChanged: ratios?.add,
    leading: leading,
    trailing: trailing,
  ),
);

double _leadingWidth(WidgetTester tester) =>
    tester.getSize(find.byKey(_leadingKey)).width;

Finder get _handle => find.byType(DsResizeHandle);

/// The handle's foreground decoration (state layer and focus ring).
ShapeDecoration _handleLayer(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(of: _handle, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as ShapeDecoration;

void main() {
  usePackageAssets();
  // Width left for the panes at 900: 900 − 24.
  const available = 876.0;
  final scheme = DsTheme.light().colorScheme;

  testWidgets('ratios split the width after the 24 dp handle', (tester) async {
    for (final ratio in DsSplitPaneRatio.values) {
      await pumpDesktop(tester, _pane(ratio: ratio));
      expect(
        _leadingWidth(tester),
        closeTo(ratio.leadingFraction * available, 0.01),
        reason: '$ratio',
      );
      expect(
        _leadingWidth(tester) +
            tester.getSize(find.byKey(_trailingKey)).width +
            DsSize.resizeHandle,
        closeTo(900, 0.01),
      );
      expect(tester.getSize(_handle), const Size(24, 360));
      expect(
        tester.getTopLeft(_handle).dx,
        closeTo(_leadingWidth(tester), 0.01),
      );
      expect(tester.getSize(find.byKey(_trailingKey)).height, 360);
    }
    expect(DsSplitPaneRatio.leftWide.leadingFraction, 0.65);
    final grip = find.descendant(
      of: _handle,
      matching: find.byWidgetPredicate(
        (w) => w is SizedBox && w.width == DsSize.resizeGripWidth,
      ),
    );
    expect(tester.getSize(grip), const Size(2, 48));
  });

  testWidgets('drag resizes within the minimums and reports the ratio', (
    tester,
  ) async {
    final ratios = <double>[];
    await pumpDesktop(
      tester,
      _pane(ratio: DsSplitPaneRatio.balanced, ratios: ratios),
    );
    final start = _leadingWidth(tester);
    await tester.drag(_handle, const Offset(100, 0), touchSlopX: 0);
    await tester.pump();
    expect(_leadingWidth(tester), closeTo(start + 100, 0.01));
    expect(ratios.last, closeTo(_leadingWidth(tester) / available, 0.001));
    await tester.drag(_handle, const Offset(-800, 0), touchSlopX: 0);
    await tester.pump();
    expect(_leadingWidth(tester), DsSize.splitPaneMinPane);
    await tester.drag(_handle, const Offset(900, 0), touchSlopX: 0);
    await tester.pump();
    expect(_leadingWidth(tester), available - DsSize.splitPaneMinPane);
  });

  testWidgets('the handle follows the pointer past a limit and per frame', (
    tester,
  ) async {
    await pumpDesktop(tester, _pane(ratio: DsSplitPaneRatio.balanced));
    const start = available / 2;
    final gesture = await tester.startGesture(tester.getCenter(_handle));
    await gesture.moveBy(const Offset(-300, 0));
    await tester.pump();
    expect(_leadingWidth(tester), DsSize.splitPaneMinPane);
    // Back to 50 dp left of where the drag began.
    await gesture.moveBy(const Offset(250, 0));
    await tester.pump();
    expect(_leadingWidth(tester), closeTo(start - 50, 0.01));
    // Two updates within one frame add up.
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(_leadingWidth(tester), closeTo(start + 10, 0.01));
    await gesture.up();
  });

  testWidgets('RTL: dragging toward the end (left) widens the leading pane', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      _pane(ratio: DsSplitPaneRatio.balanced),
      direction: TextDirection.rtl,
    );
    expect(
      tester.getTopLeft(find.byKey(_leadingKey)).dx,
      greaterThan(tester.getTopLeft(find.byKey(_trailingKey)).dx),
    );
    final start = _leadingWidth(tester);
    await tester.drag(_handle, const Offset(-100, 0), touchSlopX: 0);
    await tester.pump();
    expect(_leadingWidth(tester), closeTo(start + 100, 0.01));
  });

  testWidgets('keyboard: arrows 16 dp, Home, End; limits ignored', (
    tester,
  ) async {
    final ratios = <double>[];
    await pumpDesktop(
      tester,
      _pane(ratio: DsSplitPaneRatio.balanced, ratios: ratios),
    );
    await pressKey(tester, LogicalKeyboardKey.tab);
    const half = available / 2;
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(_leadingWidth(tester), closeTo(half + 16, 0.01));
    await pressKey(tester, LogicalKeyboardKey.arrowLeft);
    await pressKey(tester, LogicalKeyboardKey.arrowLeft);
    expect(_leadingWidth(tester), closeTo(half - 16, 0.01));
    await pressKey(tester, LogicalKeyboardKey.home);
    expect(_leadingWidth(tester), DsSize.splitPaneMinPane);
    final count = ratios.length;
    await pressKey(tester, LogicalKeyboardKey.arrowLeft);
    await pressKey(tester, LogicalKeyboardKey.home);
    expect(ratios, hasLength(count));
    await pressKey(tester, LogicalKeyboardKey.end);
    expect(_leadingWidth(tester), available - DsSize.splitPaneMinPane);
  });

  testWidgets('keyboard in RTL: → moves the handle right, shrinking', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      _pane(ratio: DsSplitPaneRatio.balanced),
      direction: TextDirection.rtl,
    );
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(_leadingWidth(tester), closeTo(available / 2 - 16, 0.01));
  });

  testWidgets('focus ring 2 dp Primary; hover 8 % and drag 10 % layers', (
    tester,
  ) async {
    await pumpDesktop(tester, _pane());
    await pressKey(tester, LogicalKeyboardKey.tab);
    final ring = (_handleLayer(tester).shape as StadiumBorder).side;
    expect(ring.color, scheme.primary);
    expect(ring.width, 2);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(_handle));
    await tester.pump();
    expect(_handleLayer(tester).color?.a, closeTo(DsState.hover, 0.01));
    final drag = await tester.startGesture(tester.getCenter(_handle));
    await drag.moveBy(const Offset(10, 0));
    await tester.pump();
    expect(_handleLayer(tester).color?.a, closeTo(DsState.pressed, 0.01));
    await drag.up();
  });

  testWidgets('handle is a slider with numeric percent values', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpDesktop(tester, _pane());
    final node = find.bySemanticsLabel('Resize panes');
    expect(
      tester.getSemantics(node),
      isSemantics(
        label: 'Resize panes',
        value: '65',
        increasedValue: '67',
        decreasedValue: '63',
        isSlider: true,
        isFocusable: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    final data = tester.getSemantics(node).getSemanticsData();
    expect(data.minValue, '${(240 / available * 100).round()}');
    expect(data.maxValue, '${((available - 240) / available * 100).round()}');
    tester.semantics.performAction(
      find.semantics.byLabel('Resize panes'),
      SemanticsAction.increase,
    );
    await tester.pump();
    expect(_leadingWidth(tester), closeTo(0.65 * available + 16, 0.01));
    handle.dispose();
  });

  testWidgets('order: leading, handle, trailing for Tab and semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpDesktop(
      tester,
      _pane(
        leading: DsButton(label: 'Leading', onPressed: () {}),
        trailing: DsButton(label: 'Trailing', onPressed: () {}),
      ),
    );
    final focused = <String>[];
    for (var i = 0; i < 3; i++) {
      await pressKey(tester, LogicalKeyboardKey.tab);
      final context = FocusManager.instance.primaryFocus?.context;
      focused.add(
        context?.findAncestorWidgetOfExactType<DsResizeHandle>() != null
            ? 'handle'
            : context?.findAncestorWidgetOfExactType<DsButton>()?.label ?? '',
      );
    }
    expect(focused, ['Leading', 'handle', 'Trailing']);

    final labels = semanticsLabels(tester);
    expect(labels, ['Leading', 'Resize panes', 'Trailing']);
    handle.dispose();
  });

  testWidgets('min equal to max: handle without focus or semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    // 504 − 24 = 480: both panes at their 240 minimum.
    await pumpDesktop(tester, _pane(width: 504));
    expect(_handle, findsOneWidget);
    expect(find.bySemanticsLabel('Resize panes'), findsNothing);
    await pressKey(tester, LogicalKeyboardKey.tab);
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<DsResizeHandle>(),
      isNull,
    );
    await tester.drag(_handle, const Offset(50, 0), touchSlopX: 0);
    expect(_leadingWidth(tester), 240);
    handle.dispose();
  });

  testWidgets('a new ratio resets the split', (tester) async {
    await pumpDesktop(tester, _pane());
    await tester.drag(_handle, const Offset(-50, 0), touchSlopX: 0);
    await pumpDesktop(tester, _pane(ratio: DsSplitPaneRatio.rightWide));
    expect(_leadingWidth(tester), closeTo(0.35 * available, 0.01));
  });

  testWidgets('narrow: stacked without a handle; unbounded height hugs', (
    tester,
  ) async {
    await pumpDesktop(tester, _pane(width: 400));
    expect(_handle, findsNothing);
    expect(
      tester.getTopLeft(find.byKey(_trailingKey)).dy,
      greaterThan(tester.getBottomLeft(find.byKey(_leadingKey)).dy),
    );
    expect(tester.takeException(), isNull);

    await pumpDesktop(
      tester,
      SingleChildScrollView(child: _pane(height: null)),
    );
    expect(tester.takeException(), isNull);
    // Side by side, the row takes the taller pane's height.
    expect(tester.getSize(find.byType(DsSplitPane)).height, 120);
    expect(tester.getSize(_handle).height, 120);
    await pumpDesktop(
      tester,
      SingleChildScrollView(child: _pane(width: 400, height: null)),
    );
    expect(tester.getSize(find.byType(DsSplitPane)).height, 120 + 8 + 80);
  });

  testWidgets('unbounded width: 900 wide, stacked branch finite', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _pane(width: null),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(DsSplitPane)).width,
      DsSize.splitPaneDefaultWidth,
    );
    await pumpDesktop(
      tester,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _pane(width: null, minLeading: 800),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(_handle, findsNothing);
    expect(
      tester.getSize(find.byType(DsSplitPane)).width,
      DsSize.splitPaneDefaultWidth,
    );
  });

  testWidgets('320 wide, text scale 2: no overflow', (tester) async {
    await pumpDesktop(
      tester,
      _pane(
        width: 320,
        leading: const DsResizablePanel(
          title: 'Основная панель',
          child: Text('Дополнительная информация'),
        ),
        trailing: const DsResizablePanel(
          title: 'Дополнительная панель',
          child: Text('Дополнительная информация'),
        ),
      ),
      size: const Size(320, 800),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
