import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pumpMenu(
    WidgetTester tester, {
    List<DsMenuItem>? items,
    bool loading = false,
  }) => pumpDesktop(
    tester,
    Padding(
      padding: const EdgeInsets.only(left: 900, top: 40),
      child: DsTableRowMenu(
        semanticLabel: 'Actions for Dana T.',
        loading: loading,
        items: items ?? [DsMenuItem(label: 'Suspend', onSelected: () {})],
      ),
    ),
  );

  testWidgets('opens under the button at its end edge and runs the action', (
    tester,
  ) async {
    var runs = 0;
    await pumpMenu(
      tester,
      items: [
        DsMenuItem(label: 'Suspend', onSelected: () => runs++),
        DsMenuItem(
          label: 'Delete',
          destructive: true,
          separated: true,
          onSelected: () {},
        ),
      ],
    );
    final button = tester.getRect(find.byType(DsIconButton));
    expect(button.size, const Size.square(DsSize.buttonSmall));
    await tester.tap(find.bySemanticsLabel('Actions for Dana T.'));
    await tester.pumpAndSettle();
    final menu = tester.getRect(find.byType(DsMenu));
    expect(menu.top, greaterThanOrEqualTo(button.bottom));
    expect(menu.right, closeTo(button.right, 1));

    await tester.tap(find.text('Suspend'));
    await tester.pumpAndSettle();
    expect(runs, 1);
    expect(find.byType(DsMenu), findsNothing);
  });

  testWidgets('keyboard: Enter opens, Escape returns focus to the button', (
    tester,
  ) async {
    await pumpMenu(tester);
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Suspend'), findsOneWidget);
    await pressKey(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Suspend'), findsNothing);
    final focused = FocusManager.instance.primaryFocus?.context;
    expect(
      focused?.findAncestorWidgetOfExactType<DsIconButton>(),
      isNotNull,
    );
  });

  testWidgets('loading ignores taps', (tester) async {
    await pumpMenu(tester, loading: true);
    await tester.tap(find.byType(DsIconButton));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Suspend'), findsNothing);
  });

  testWidgets('without items there is no button', (tester) async {
    await pumpMenu(tester, items: const []);
    expect(find.byType(DsIconButton), findsNothing);
  });
}
