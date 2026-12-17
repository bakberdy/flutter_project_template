import 'package:design_system/design_system.dart';
import 'package:design_system/src/desktop/layout/internal/ds_resize_handle.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

const _title = 'Название панели';
const _content = 'Здесь можно разместить пояснение';

DsResizablePanel _panel({
  bool expanded = true,
  List<Object>? calls,
  bool interactive = true,
  DsPanelResizeEdge edge = DsPanelResizeEdge.none,
  double maxWidth = double.infinity,
}) => DsResizablePanel(
  title: _title,
  expanded: expanded,
  onExpandedChanged: interactive ? (value) => calls?.add(value) : null,
  resizeEdge: edge,
  maxWidth: maxWidth,
  onWidthChanged: (value) => calls?.add(value),
  child: const Text(_content),
);

/// The panel's decorations, outermost first (never the handle's).
Finder get _panelBoxes => find.descendant(
  of: find.byType(DsResizablePanel),
  matching: find.ancestor(
    of: find.text(_title),
    matching: find.byType(DecoratedBox),
  ),
);

/// The panel surface (without the resize handle).
Finder get _surface => _panelBoxes.first;

ShapeDecoration _foreground(WidgetTester tester) =>
    tester
            .widgetList<DecoratedBox>(_panelBoxes)
            .firstWhere((b) => b.position == DecorationPosition.foreground)
            .decoration
        as ShapeDecoration;

Finder get _handle => find.byType(DsResizeHandle);

void main() {
  usePackageAssets();
  final scheme = DsTheme.light().colorScheme;

  testWidgets('expanded shows the content; layout and border from Figma', (
    tester,
  ) async {
    await pumpDesktop(tester, SizedBox(width: 480, child: _panel()));
    expect(find.text(_content), findsOneWidget);
    final panel = tester.getRect(find.byType(DsResizablePanel));
    expect(panel.width, 480);
    expect(
      tester.getTopLeft(find.text(_title)) - panel.topLeft,
      const Offset(16, 16),
    );
    expect(
      tester.getTopLeft(find.text(_content)).dy -
          tester.getBottomLeft(find.text(_title)).dy,
      8,
    );
    final title = tester.widget<Text>(find.text(_title));
    expect(
      title.style?.fontSize,
      DsTheme.light().textTheme.titleMedium?.fontSize,
    );
    final background = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(DsResizablePanel),
            matching: find.byType(DecoratedBox),
          ),
        )
        .firstWhere(
          (b) =>
              b.position == DecorationPosition.background &&
              b.decoration is ShapeDecoration &&
              (b.decoration as ShapeDecoration).color == scheme.surface,
        );
    final side =
        ((background.decoration as ShapeDecoration).shape
                as RoundedRectangleBorder)
            .side;
    expect(side.color, scheme.outlineVariant);
    expect(side.width, 1);
    expect(
      tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
      0.25,
    );
  });

  testWidgets('collapsed hides the content; arrow points to the end', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      SizedBox(width: 480, child: _panel(expanded: false)),
    );
    await tester.pumpAndSettle();
    expect(find.text(_content), findsNothing);
    expect(
      tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
      0,
    );
    expect(
      tester.getSize(find.byType(DsResizablePanel)).height,
      16 + 24 + 16,
    );
    await pumpDesktop(
      tester,
      SizedBox(width: 480, child: _panel()),
      direction: TextDirection.rtl,
    );
    expect(
      tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
      -0.25,
    );
  });

  testWidgets('collapsing animates; reduced motion switches at once', (
    tester,
  ) async {
    await pumpDesktop(tester, SizedBox(width: 480, child: _panel()));
    await pumpDesktop(
      tester,
      SizedBox(width: 480, child: _panel(expanded: false)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_content), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text(_content), findsNothing);

    Widget reduced(bool expanded) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: SizedBox(width: 480, child: _panel(expanded: expanded)),
      ),
    );
    await pumpDesktop(tester, reduced(true));
    await pumpDesktop(tester, reduced(false));
    expect(find.text(_content), findsNothing);
  });

  testWidgets('header toggles by tap, Enter and Space; expanded semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final calls = <Object>[];
    await pumpDesktop(
      tester,
      SizedBox(width: 480, child: _panel(calls: calls)),
    );
    await tester.tap(find.text(_title));
    expect(calls, [false]);
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.enter);
    await pressKey(tester, LogicalKeyboardKey.space);
    expect(calls, [false, false, false]);
    expect(
      tester.getSemantics(find.bySemanticsLabel(_title)),
      isSemantics(
        label: _title,
        isButton: true,
        isEnabled: true,
        isExpanded: true,
        hasTapAction: true,
        isFocusable: true,
        isFocused: true,
      ),
    );
    final ring = (_foreground(tester).shape as RoundedRectangleBorder).side;
    expect(ring.color, scheme.primary);
    expect(ring.width, 2);
    handle.dispose();
  });

  testWidgets('hover and press lay On Surface over the panel', (tester) async {
    await pumpDesktop(tester, SizedBox(width: 480, child: _panel()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text(_title)));
    await tester.pump();
    expect(_foreground(tester).color?.a, closeTo(DsState.hover, 0.01));
    final press = await tester.startGesture(
      tester.getCenter(find.text(_title)),
    );
    await tester.pump();
    expect(_foreground(tester).color?.a, closeTo(DsState.pressed, 0.01));
    await press.up();
  });

  testWidgets('without a callback the header is inert', (tester) async {
    await pumpDesktop(
      tester,
      SizedBox(width: 480, child: _panel(interactive: false)),
    );
    await tester.tap(find.text(_title));
    await pressKey(tester, LogicalKeyboardKey.tab);
    expect(_foreground(tester).color, isNull);
    expect(
      (_foreground(tester).shape as RoundedRectangleBorder).side,
      BorderSide.none,
    );
  });

  testWidgets('no edge: fills the width; 480 when unbounded', (tester) async {
    await pumpDesktop(tester, SizedBox(width: 300, child: _panel()));
    expect(tester.getSize(find.byType(DsResizablePanel)).width, 300);
    expect(find.byType(DsResizeHandle), findsNothing);
    await pumpDesktop(
      tester,
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: _panel()),
    );
    expect(
      tester.getSize(find.byType(DsResizablePanel)).width,
      DsSize.resizablePanelDefaultWidth,
    );
  });

  testWidgets('end edge: drag and keys resize; reports clamped values', (
    tester,
  ) async {
    final calls = <Object>[];
    await pumpDesktop(
      tester,
      _panel(calls: calls, edge: DsPanelResizeEdge.end, maxWidth: 600),
    );
    expect(tester.getSize(_surface).width, 480);
    expect(tester.getTopLeft(_handle).dx, tester.getTopRight(_surface).dx);
    expect(tester.getSize(_handle).height, tester.getSize(_surface).height);
    await tester.drag(_handle, const Offset(50, 0), touchSlopX: 0);
    await tester.pump();
    expect(tester.getSize(_surface).width, 530);
    expect(calls.last, 530);
    await tester.drag(_handle, const Offset(400, 0), touchSlopX: 0);
    await tester.pump();
    expect(tester.getSize(_surface).width, 600);
    expect(calls.last, 600);
    final count = calls.length;
    await tester.drag(_handle, const Offset(100, 0), touchSlopX: 0);
    await tester.pump();
    // Header, then handle.
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.end);
    expect(calls, hasLength(count));
    await pressKey(tester, LogicalKeyboardKey.home);
    expect(tester.getSize(_surface).width, DsSize.resizablePanelMinWidth);
    expect(calls.last, DsSize.resizablePanelMinWidth);
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(
      tester.getSize(_surface).width,
      DsSize.resizablePanelMinWidth + 16,
    );
  });

  testWidgets('end edge in RTL: handle on the left, → shrinks', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      _panel(edge: DsPanelResizeEdge.end),
      direction: TextDirection.rtl,
    );
    expect(tester.getTopRight(_handle).dx, tester.getTopLeft(_surface).dx);
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(tester.getSize(_surface).width, 480 - 16);
    await pressKey(tester, LogicalKeyboardKey.arrowLeft);
    await pressKey(tester, LogicalKeyboardKey.arrowLeft);
    expect(tester.getSize(_surface).width, 480 + 16);
  });

  testWidgets('start edge: panel at the end, handle follows the pointer', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      SizedBox(width: 900, child: _panel(edge: DsPanelResizeEdge.start)),
    );
    expect(tester.getTopRight(_surface).dx, 900);
    expect(tester.getTopRight(_handle).dx, tester.getTopLeft(_surface).dx);
    final handleStart = tester.getTopLeft(_handle).dx;
    await tester.drag(_handle, const Offset(-40, 0), touchSlopX: 0);
    await tester.pump();
    expect(tester.getSize(_surface).width, 520);
    expect(tester.getTopLeft(_handle).dx, handleStart - 40);
    expect(tester.getTopRight(_surface).dx, 900);
  });

  testWidgets('start edge: handle first for Tab and semantics; keys', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpDesktop(
      tester,
      SizedBox(width: 900, child: _panel(edge: DsPanelResizeEdge.start)),
    );
    final labels = semanticsLabels(tester);
    expect(labels.take(2), ['Resize $_title', _title]);

    await pressKey(tester, LogicalKeyboardKey.tab);
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<DsResizeHandle>(),
      isNotNull,
    );
    // → moves the start handle right: the panel narrows.
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(tester.getSize(_surface).width, 480 - 16);
    await pressKey(tester, LogicalKeyboardKey.arrowLeft);
    await pressKey(tester, LogicalKeyboardKey.arrowLeft);
    expect(tester.getSize(_surface).width, 480 + 16);
    handle.dispose();
  });

  testWidgets('a new width resets; the same width keeps a dragged size', (
    tester,
  ) async {
    Widget panel(double width) => DsResizablePanel(
      title: _title,
      resizeEdge: DsPanelResizeEdge.end,
      width: width,
      child: const Text(_content),
    );
    await pumpDesktop(tester, panel(480));
    await tester.drag(_handle, const Offset(60, 0), touchSlopX: 0);
    await pumpDesktop(tester, panel(480));
    expect(tester.getSize(_surface).width, 540);
    await pumpDesktop(tester, panel(300));
    expect(tester.getSize(_surface).width, 300);
  });

  testWidgets('the parent width bounds the panel; handle named by title', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpDesktop(
      tester,
      SizedBox(width: 400, child: _panel(edge: DsPanelResizeEdge.end)),
    );
    expect(tester.getSize(_surface).width, 400 - 24);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Resize $_title')),
      isSemantics(
        label: 'Resize $_title',
        value: '376',
        increasedValue: '376',
        decreasedValue: '360',
        isSlider: true,
        isFocusable: true,
        hasDecreaseAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('200 wide: no room to resize, handle inert, no overflow', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final edge in [DsPanelResizeEdge.start, DsPanelResizeEdge.end]) {
      final calls = <Object>[];
      await pumpDesktop(
        tester,
        SizedBox(
          width: 200,
          child: _panel(edge: edge, calls: calls),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$edge');
      expect(tester.getSize(_surface).width, 176, reason: '$edge');
      expect(find.bySemanticsLabel('Resize $_title'), findsNothing);
      await tester.drag(_handle, const Offset(-50, 0), touchSlopX: 0);
      expect(calls, isEmpty, reason: '$edge');
    }
    handle.dispose();
  });

  testWidgets('unbounded width without maxWidth: finite maximum', (
    tester,
  ) async {
    final calls = <Object>[];
    await pumpDesktop(
      tester,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _panel(edge: DsPanelResizeEdge.end, calls: calls),
      ),
    );
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.end);
    expect(tester.takeException(), isNull);
    expect(calls.last, DsSize.resizablePanelUnboundedMaxWidth);
    expect(
      tester.getSize(_surface).width,
      DsSize.resizablePanelUnboundedMaxWidth,
    );
  });

  testWidgets('long content scrolls under a bounded height', (tester) async {
    await pumpDesktop(
      tester,
      SizedBox(
        width: 480,
        height: 200,
        child: DsResizablePanel(
          title: _title,
          child: Column(
            children: [for (var i = 0; i < 20; i++) Text('$_content $i')],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    final top = tester.getTopLeft(find.text('$_content 1')).dy;
    await tester.drag(find.text('$_content 1'), const Offset(0, -100));
    await tester.pump();
    expect(tester.getTopLeft(find.text('$_content 1')).dy, lessThan(top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('320 wide, text scale 2: no overflow', (tester) async {
    await pumpDesktop(
      tester,
      SizedBox(width: 320, child: _panel()),
      size: const Size(320, 800),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
