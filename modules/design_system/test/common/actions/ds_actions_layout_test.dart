import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

/// One case per action family: its name and the widget.
typedef _Case = (String, Widget);

void main() {
  usePackageAssets();

  void noop() {}

  List<_Case> cases(String label) => [
    (
      'Button',
      DsButton(
        label: label,
        onPressed: noop,
        leadingIcon: DsIcons.add,
        trailingIcon: DsIcons.arrowForward,
      ),
    ),
    (
      'IconButton',
      DsIconButton(
        icon: DsIcons.add,
        semanticLabel: label,
        onPressed: noop,
      ),
    ),
    (
      'ToggleIconButton',
      DsToggleIconButton(
        selected: false,
        unselectedIcon: DsIcons.bookmark,
        selectedIcon: DsIcons.bookmarkFilled,
        semanticLabel: label,
        onChanged: (_) {},
      ),
    ),
    (
      'FAB',
      DsFab(icon: DsIcons.add, label: label, onPressed: noop),
    ),
    (
      'FAB extended',
      DsFab(
        icon: DsIcons.add,
        label: label,
        onPressed: noop,
        type: DsFabType.extended,
      ),
    ),
    (
      'SplitButton',
      DsSplitButton(
        label: label,
        menuSemanticLabel: 'Menu',
        onPressed: noop,
        menuItems: [
          DsMenuItem(
            label: label,
            icon: DsIcons.moreVert,
            onSelected: noop,
          ),
        ],
      ),
    ),
    (
      'ButtonGroup',
      DsButtonGroup(
        children: [
          DsButton(label: label, onPressed: noop),
          DsButton(label: label, onPressed: noop),
        ],
      ),
    ),
    ('Link', DsLink(label: label, onPressed: noop)),
    ('Apple', DsAppleButton(onPressed: noop)),
    ('Google', DsGoogleButton(onPressed: noop)),
  ];

  Widget column(Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [child],
  );

  Widget topCenter(Widget child) =>
      Align(alignment: Alignment.topCenter, child: child);

  testWidgets('at 320 with a long label nothing overflows', (tester) async {
    for (final (name, widget) in cases(longLabel)) {
      await pumpAction(tester, widget, width: 320, layout: column);
      expect(tester.takeException(), isNull, reason: name);
      for (final frame in tester.elementList(actionFrame)) {
        expect(
          tester.getSize(find.byWidget(frame.widget)).width,
          lessThanOrEqualTo(320),
          reason: name,
        );
      }
      // A link wraps by words (Figma `Shared/Link`); the rest cut the
      // label with an ellipsis.
      if (name != 'Link' && find.text(longLabel).evaluate().isNotEmpty) {
        expect(isEllipsized(tester, longLabel), isTrue, reason: name);
      }
    }
  });

  testWidgets('at 1440 fill components fill, hug components keep width', (
    tester,
  ) async {
    for (final (name, widget) in cases('Далее')) {
      await pumpAction(tester, widget, width: 1440, layout: topCenter);
      expect(tester.takeException(), isNull, reason: name);
      final width = tester.getSize(find.byWidget(widget)).width;
      final fills = switch (name) {
        'Button' ||
        'SplitButton' ||
        'ButtonGroup' ||
        'Apple' ||
        'Google' => true,
        _ => false,
      };
      if (fills) {
        expect(width, 1440, reason: name);
      } else {
        expect(width, lessThan(400), reason: name);
      }
    }
  });

  testWidgets('at text scale 2 nothing overflows or clips', (tester) async {
    for (final (name, widget) in cases(longLabel)) {
      await pumpAction(
        tester,
        widget,
        width: 320,
        textScale: 2,
        layout: column,
      );
      expect(tester.takeException(), isNull, reason: name);
      for (final text in tester.elementList(find.byType(Text))) {
        final paragraph = tester.renderObject<RenderBox>(
          find.byWidget(text.widget),
        );
        final frame = tester.getRect(
          find
              .ancestor(of: find.byWidget(text.widget), matching: actionFrame)
              .first,
        );
        final rect = paragraph.localToGlobal(Offset.zero) & paragraph.size;
        expect(
          frame.contains(rect.topLeft) &&
              frame.contains(rect.bottomRight - const Offset(1, 1)),
          isTrue,
          reason: '$name: text outside its frame',
        );
      }
    }
  });

  testWidgets('keyboard focus rings every action without moving it', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    for (final (name, widget) in cases('Далее')) {
      await pumpAction(tester, widget, layout: column);
      final before = tester.getRect(actionFrame.first);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final rings = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(
            of: actionFrame.first,
            matching: find.byType(DecoratedBox),
          ),
        ))
          if (box.position == DecorationPosition.foreground &&
              box.decoration is ShapeDecoration)
            (box.decoration as ShapeDecoration).shape,
      ];
      expect(rings, hasLength(1), reason: name);
      final side = (rings.single as OutlinedBorder).side;
      expect(side.width, 2, reason: name);
      expect(side.strokeAlign, BorderSide.strokeAlignInside, reason: name);
      expect(tester.getRect(actionFrame.first), before, reason: name);
    }
  });
}
