import 'dart:ui' show SemanticsAction;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/search/internal/ds_search_control.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import '../inputs/support/input_harness.dart';

const _placeholder = 'Find a meetup or place';

final Finder _control = find.byType(DsSearchControl);
final Finder _clear = find.byType(DsIconButton);

/// The focus indicator of the bar, or null while hidden.
BorderSide? _focusRing(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _control, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (box.position == DecorationPosition.foreground &&
        decoration is ShapeDecoration) {
      return (decoration.shape as RoundedRectangleBorder).side;
    }
  }
  return null;
}

void main() {
  usePackageAssets();

  group('DsSearchBar layout', () {
    testWidgets('empty: fills the width, 48 high, padding 4 · 16, gap 12', (
      tester,
    ) async {
      await pumpField(tester, const DsSearchBar(placeholder: _placeholder));
      final bar = tester.getRect(_control);
      expect(bar.width, 440);
      expect(bar.height, 48);
      final icon = tester.getRect(find.byType(DsIcon));
      expect(icon.size, const Size.square(20));
      expect(icon.left - bar.left, 16);
      final input = tester.getRect(find.byType(EditableText));
      expect(input.left - icon.right, 12);
      expect(bar.right - input.right, 16);
      expect(_clear, findsNothing);

      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: _control,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration;
      expect(decoration.color, schemeIn(tester).surfaceContainer);
      expect(
        (decoration.shape as RoundedRectangleBorder).borderRadius,
        DsShape.radiusFull,
      );
    });

    testWidgets('filled: 48 clear button with end padding 4, same height', (
      tester,
    ) async {
      await pumpField(
        tester,
        DsSearchBar(
          placeholder: _placeholder,
          controller: TextEditingController(text: 'hike'),
        ),
      );
      final bar = tester.getRect(_control);
      final clear = tester.getRect(_clear);
      expect(clear.size, const Size.square(48));
      expect(bar.right - clear.right, 4);
      expect(bar.height, 48, reason: 'as high as while empty');
      expect(
        clear.left - tester.getRect(find.byType(EditableText)).right,
        12,
      );
    });

    testWidgets('loading: spinner replaces clear, padding 16', (tester) async {
      await pumpField(
        tester,
        DsSearchBar(
          placeholder: _placeholder,
          loading: true,
          controller: TextEditingController(text: 'hike'),
        ),
      );
      expect(_clear, findsNothing);
      final spinner = find.byType(CircularProgressIndicator);
      expect(tester.getSize(spinner), const Size.square(20));
      final slot = tester.getRect(
        find.ancestor(of: spinner, matching: find.byType(SizedBox)).at(1),
      );
      expect(slot.size, const Size.square(24));
      expect(tester.getRect(_control).right - slot.right, 16);
    });

    for (final width in [320.0, 1440.0]) {
      testWidgets('no overflow at $width wide and text scale 2', (
        tester,
      ) async {
        await pumpField(
          tester,
          DsSearchBar(
            placeholder: longLabel,
            controller: TextEditingController(text: longLabel),
          ),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_control).width, width);
        expect(tester.getSize(_control).height, greaterThanOrEqualTo(56));
      });
    }

    testWidgets('without a width bound it takes 320', (tester) async {
      await pumpAction(
        tester,
        const DsSearchBar(placeholder: _placeholder),
        layout: (child) => Row(children: [child]),
      );
      expect(tester.getSize(_control).width, 320);
    });
  });

  group('DsSearchBar behaviour', () {
    testWidgets('clear empties the text, reports it and keeps focus', (
      tester,
    ) async {
      final changes = <String>[];
      var cleared = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await pumpField(
        tester,
        DsSearchBar(
          placeholder: _placeholder,
          focusNode: focusNode,
          onChanged: changes.add,
          onCleared: () => cleared++,
        ),
      );
      await tester.enterText(find.byType(EditableText), 'hike');
      await tester.pump();
      expect(_clear, findsOneWidget);
      await tester.tap(_clear);
      await tester.pump();
      expect(find.text('hike'), findsNothing);
      expect(changes.last, '');
      expect(cleared, 1);
      expect(focusNode.hasFocus, isTrue);
      expect(_clear, findsNothing);
    });

    testWidgets('Enter submits the query', (tester) async {
      String? submitted;
      await pumpField(
        tester,
        DsSearchBar(
          placeholder: _placeholder,
          onSubmitted: (value) => submitted = value,
        ),
      );
      await tester.enterText(find.byType(EditableText), 'hike');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(submitted, 'hike');
    });

    testWidgets('focus by touch shows no ring, also while typing', (
      tester,
    ) async {
      await pumpField(tester, const DsSearchBar(placeholder: _placeholder));
      await tester.tap(_control);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pump();
      expect(_focusRing(tester), isNull);
    });

    testWidgets('focus by keyboard shows the 2 dp Primary ring', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await pumpField(tester, const DsSearchBar(placeholder: _placeholder));
      expect(_focusRing(tester), isNull);
      await tester.tap(_control);
      await tester.pump();
      final ring = _focusRing(tester);
      expect(ring?.color, schemeIn(tester).primary);
      expect(ring?.width, 2);
    });

    testWidgets('disabled: 38 % opacity, no clear, no focus', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await pumpField(
        tester,
        DsSearchBar(
          placeholder: _placeholder,
          enabled: false,
          focusNode: focusNode,
          controller: TextEditingController(text: 'hike'),
        ),
      );
      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        DsState.disabledContent,
      );
      expect(_clear, findsNothing);
      await tester.tap(_control);
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('the input is named by the placeholder', (tester) async {
      await pumpField(tester, const DsSearchBar(placeholder: _placeholder));
      expect(inputSemantics(tester).label, contains(_placeholder));
    });

    testWidgets('clear button is named "Clear search"', (tester) async {
      await pumpField(
        tester,
        DsSearchBar(
          placeholder: _placeholder,
          controller: TextEditingController(text: 'hike'),
        ),
      );
      expect(find.bySemanticsLabel('Clear search'), findsOneWidget);
    });

    testWidgets('typing keeps working with hardware keys', (tester) async {
      await pumpField(tester, const DsSearchBar(placeholder: _placeholder));
      await tester.tap(_control);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('the pill shows the text cursor when enabled', (tester) async {
    MouseCursor cursorOf() => tester
        .widget<MouseRegion>(
          find
              .descendant(of: _control, matching: find.byType(MouseRegion))
              .first,
        )
        .cursor;
    await pumpField(tester, const DsSearchBar(placeholder: _placeholder));
    expect(cursorOf(), SystemMouseCursors.text);
    await pumpField(
      tester,
      const DsSearchBar(placeholder: _placeholder, enabled: false),
    );
    expect(cursorOf(), MouseCursor.defer);
  });

  testWidgets('the padding adds no unlabelled tap node', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpField(tester, const DsSearchBar(placeholder: _placeholder));
    final tappable = <SemanticsNode>[];
    void visit(SemanticsNode node) {
      if (node.getSemanticsData().hasAction(SemanticsAction.tap) &&
          !node.flagsCollection.isTextField) {
        tappable.add(node);
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    final root = tester
        .binding
        .renderViews
        .first
        .owner
        ?.semanticsOwner
        ?.rootSemanticsNode;
    expect(root, isNotNull);
    if (root != null) {
      visit(root);
    }
    expect(tappable, isEmpty);
    handle.dispose();
  });

  testWidgets('a screen reader hears the placeholder once', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpField(tester, const DsSearchBar(placeholder: _placeholder));

    final data = tester
        .getSemantics(find.byType(EditableText))
        .getSemanticsData();
    expect(data.label, _placeholder);
    // Still drawn.
    expect(find.text(_placeholder), findsOneWidget);
    semantics.dispose();
  });
}
