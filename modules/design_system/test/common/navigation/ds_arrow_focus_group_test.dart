import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';

/// A focusable 48 box named [label].
class _Item extends StatelessWidget {
  const _Item(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Focus(
    debugLabel: label,
    child: SizedBox.square(dimension: 48, child: Text(label)),
  );
}

FocusNode _node(WidgetTester tester, String label) =>
    Focus.of(tester.element(find.text(label)));

void main() {
  testWidgets('horizontal: → / ← follow the screen, mirrored in RTL', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await pumpDesktop(
        tester,
        const DsArrowFocusGroup(
          axis: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [_Item('a'), _Item('b'), _Item('c')],
          ),
        ),
        direction: direction,
      );
      _node(tester, 'b').requestFocus();
      await tester.pump();
      await pressKey(tester, LogicalKeyboardKey.arrowRight);
      // In RTL 'a' is on the right of 'b'.
      final right = direction == TextDirection.ltr ? 'c' : 'a';
      expect(_node(tester, right).hasFocus, isTrue, reason: direction.name);
      // Vertical keys are left to the enclosing widgets.
      await pressKey(tester, LogicalKeyboardKey.arrowDown);
      expect(_node(tester, right).hasFocus, isTrue);
    }
  });

  testWidgets('ends: the key is ignored and bubbles to the parent', (
    tester,
  ) async {
    var parentKeys = 0;
    await pumpDesktop(
      tester,
      Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.arrowDown) {
            parentKeys++;
          }
          return KeyEventResult.ignored;
        },
        child: const DsArrowFocusGroup(
          axis: Axis.vertical,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_Item('a'), _Item('b')],
          ),
        ),
      ),
    );
    _node(tester, 'a').requestFocus();
    await tester.pump();
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    expect(_node(tester, 'b').hasFocus, isTrue);
    expect(parentKeys, 0);
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    expect(_node(tester, 'b').hasFocus, isTrue);
    expect(parentKeys, 1);
  });

  testWidgets('ties on the axis are ordered by the other axis', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      const DsArrowFocusGroup(
        axis: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Item('a'),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [_Item('top'), _Item('bottom')],
            ),
          ],
        ),
      ),
    );
    _node(tester, 'a').requestFocus();
    await tester.pump();
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(_node(tester, 'top').hasFocus, isTrue);
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(_node(tester, 'bottom').hasFocus, isTrue);
  });

  testWidgets('a node outside the group between its items is skipped', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      const SizedBox(
        width: 300,
        height: 48,
        child: Stack(
          children: [
            DsArrowFocusGroup(
              axis: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [_Item('a'), SizedBox(width: 100), _Item('b')],
              ),
            ),
            Positioned(left: 70, top: 0, child: _Item('outside')),
          ],
        ),
      ),
    );
    _node(tester, 'a').requestFocus();
    await tester.pump();
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(_node(tester, 'b').hasFocus, isTrue);
    expect(_node(tester, 'outside').hasFocus, isFalse);
  });

  testWidgets('the newly focused item is scrolled into view', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpDesktop(
      tester,
      SizedBox(
        height: 100,
        child: SingleChildScrollView(
          controller: controller,
          child: DsArrowFocusGroup(
            axis: Axis.vertical,
            child: Column(
              children: [for (var i = 0; i < 6; i++) _Item('$i')],
            ),
          ),
        ),
      ),
    );
    _node(tester, '1').requestFocus();
    await tester.pump();
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_node(tester, '3').hasFocus, isTrue);
    expect(controller.offset, greaterThan(0));
  });
}
