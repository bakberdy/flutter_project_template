import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'overlay_harness.dart';

void main() {
  usePackageAssets();

  List<DsMenuItem> items(
    List<String> log, {
    bool selection = false,
  }) => [
    DsMenuItem(
      label: 'Спорт',
      icon: DsIcons.pencil,
      selected: selection,
      onSelected: () => log.add('Спорт'),
    ),
    DsMenuItem(
      label: 'Скрыто',
      icon: DsIcons.visibilityOff,
      enabled: false,
      onSelected: () => log.add('Скрыто'),
    ),
    DsMenuItem(
      label: 'Удалить',
      icon: DsIcons.trash,
      destructive: true,
      separated: true,
      onSelected: () => log.add('Удалить'),
    ),
  ];

  group('DsMenu', () {
    testWidgets('commands: title, divider, destructive tone, disabled row '
        'ignores taps', (tester) async {
      final log = <String>[];
      await pumpPanel(
        tester,
        SizedBox(
          width: 390,
          child: DsMenu(items: items(log), title: 'Действия'),
        ),
      );
      expect(find.text('Действия'), findsOneWidget);
      expect(find.byType(DsSettingsRow), findsNWidgets(3));
      expect(find.byType(DsDivider), findsOneWidget);
      expect(
        tester.widget<DsSettingsRow>(find.byType(DsSettingsRow).last).tone,
        DsActionTone.destructive,
      );
      expect(
        tester.getSize(find.byType(DsSettingsRow).first).height,
        greaterThanOrEqualTo(56),
      );
      await tester.tap(find.text('Скрыто'));
      await tester.tap(find.text('Удалить'));
      await tester.tap(find.text('Спорт'));
      expect(log, ['Удалить', 'Спорт']);
    });

    testWidgets('selection: rows carry a check and the selected one is '
        'marked', (tester) async {
      await pumpPanel(
        tester,
        SizedBox(
          width: 390,
          child: DsMenu(items: items([], selection: true), selection: true),
        ),
      );
      final first = tester.widget<DsSettingsRow>(
        find.byType(DsSettingsRow).first,
      );
      expect(first.accessory, DsSettingsAccessory.check);
      expect(first.selected, isTrue);
      expect(
        tester.widget<DsSettingsRow>(find.byType(DsSettingsRow).last).selected,
        isFalse,
      );
    });

    testWidgets('without selection rows have no check', (tester) async {
      await pumpPanel(
        tester,
        SizedBox(width: 390, child: DsMenu(items: items([]))),
      );
      expect(
        tester
            .widget<DsSettingsRow>(find.byType(DsSettingsRow).first)
            .accessory,
        DsSettingsAccessory.none,
      );
    });

    testWidgets('arrow keys move between rows', (tester) async {
      await pumpPanel(
        tester,
        DsMenu(
          items: [
            for (final label in ['Один', 'Два'])
              DsMenuItem(
                label: label,
                icon: DsIcons.pencil,
                onSelected: () {},
              ),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      bool focusedIn(String label) {
        final context = FocusManager.instance.primaryFocus?.context;
        if (context == null) return false;
        var found = false;
        context.visitAncestorElements((element) {
          final widget = element.widget;
          if (widget is DsSettingsRow && widget.title == label) found = true;
          return !found;
        });
        return found;
      }

      expect(focusedIn('Один'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focusedIn('Два'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(focusedIn('Один'), isTrue);
    });

    testWidgets('show opens a bottom sheet; a row closes, then runs', (
      tester,
    ) async {
      final log = <String>[];
      await pumpOverlayHost(
        tester,
        (context) => DsMenu.show(
          context,
          title: 'Действия',
          items: items(log),
        ),
        width: 390,
      );
      await openOverlay(tester);
      expect(find.byType(DsBottomSheet<void>), findsOneWidget);
      expect(find.byType(DsSettingsRow), findsNWidgets(3));
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(log, ['Удалить']);
      expect(find.byType(DsMenu), findsNothing);
    });
  });
}
