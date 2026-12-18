import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/actions/internal/ds_touch_target.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  group('semantics expose the action', () {
    final cases = <String, (Widget, Widget, Type)>{
      'labelled button': (
        DsButton(label: 'Далее', onPressed: noop),
        const DsButton(label: 'Далее', onPressed: null),
        DsButton,
      ),
      'IconButton': (
        DsIconButton(
          icon: DsIcons.add,
          semanticLabel: 'Добавить',
          onPressed: noop,
        ),
        const DsIconButton(
          icon: DsIcons.add,
          semanticLabel: 'Добавить',
          onPressed: null,
        ),
        DsIconButton,
      ),
      'FAB': (
        DsFab(icon: DsIcons.add, label: 'Создать', onPressed: noop),
        const DsFab(
          icon: DsIcons.add,
          label: 'Создать',
          onPressed: null,
        ),
        DsFab,
      ),
      'ToggleIconButton': (
        DsToggleIconButton(
          selected: false,
          unselectedIcon: DsIcons.bookmark,
          selectedIcon: DsIcons.bookmarkFilled,
          semanticLabel: 'В закладки',
          onChanged: (_) {},
        ),
        const DsToggleIconButton(
          selected: false,
          unselectedIcon: DsIcons.bookmark,
          selectedIcon: DsIcons.bookmarkFilled,
          semanticLabel: 'В закладки',
          onChanged: null,
        ),
        DsToggleIconButton,
      ),
    };

    for (final MapEntry(key: name, value: (enabled, disabled, type))
        in cases.entries) {
      testWidgets('$name: tap and focus when enabled, none when disabled', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpAction(tester, enabled);
        expect(
          tester.getSemantics(semanticsOf(type)),
          isSemantics(
            isButton: true,
            isEnabled: true,
            hasTapAction: true,
            isFocusable: true,
          ),
        );

        await pumpAction(tester, disabled);
        // `Focus` updates its focusable flag one frame after it changes.
        await tester.pump();
        expect(
          tester.getSemantics(semanticsOf(type)),
          isSemantics(
            isButton: true,
            isEnabled: false,
            hasTapAction: false,
            isFocusable: false,
          ),
        );
        semantics.dispose();
      });
    }
  });

  testWidgets('the state layer uses the DsState opacities', (
    tester,
  ) async {
    await pumpAction(
      tester,
      DsButton(
        label: 'Далее',
        onPressed: noop,
        type: DsButtonType.outlined,
      ),
    );
    final overlay = tester
        .widget<InkWell>(
          find.descendant(of: actionFrame, matching: find.byType(InkWell)),
        )
        .overlayColor;
    final color = schemeOf(tester).primary;

    expect(
      overlay?.resolve({WidgetState.pressed}),
      color.withValues(alpha: DsState.pressed),
    );
    expect(
      overlay?.resolve({WidgetState.focused}),
      color.withValues(alpha: DsState.focus),
    );
    expect(
      overlay?.resolve({WidgetState.hovered}),
      color.withValues(alpha: DsState.hover),
    );
    expect(overlay?.resolve({WidgetState.disabled}), isNull);
    expect(overlay?.resolve({}), isNull);
  });

  testWidgets('a collapsed touch target hit-tests nothing and never throws', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Center(child: DsTouchTarget(child: SizedBox.shrink())),
    );
    final target = tester.renderObject<RenderBox>(
      find.byType(DsTouchTarget),
    );
    expect(target.size, Size.zero);
    expect(
      target.hitTest(BoxHitTestResult(), position: Offset.zero),
      isFalse,
    );
    await tester.tapAt(tester.getCenter(find.byType(DsTouchTarget)));
    expect(tester.takeException(), isNull);
  });

  test('a button and a link need a label', () {
    expect(
      () => DsButton(label: '', onPressed: noop),
      throwsAssertionError,
    );
    expect(
      () => DsLink(label: '', onPressed: noop),
      throwsAssertionError,
    );
  });
}
