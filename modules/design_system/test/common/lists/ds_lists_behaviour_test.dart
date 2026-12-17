import 'dart:ui' show Tristate;

import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

Widget _stretched(Widget child) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [child],
);

Widget _rtl(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: _stretched(child),
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).dsColors;

Finder _dividers(WidgetTester tester) => find.byWidgetPredicate(
  (widget) =>
      widget is ColoredBox && widget.color == _scheme(tester).outlineVariant,
);

/// A call-site wrapper (for example a swipeable row) that declares the
/// inset of the row it wraps.
class _WrappedRow extends StatelessWidget implements DsGroupedRow {
  const _WrappedRow({required this.title});

  final String title;

  @override
  bool get hasLeading => true;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    child: DsSettingsRow(
      title: title,
      leadingIcon: DsIcons.person,
      onTap: () {},
    ),
  );
}

/// Whether [finder]'s nearest [Transform] mirrors it horizontally.
bool _mirrored(WidgetTester tester, Finder finder) {
  final transform = tester.widget<Transform>(
    find.ancestor(of: finder, matching: find.byType(Transform)).first,
  );
  return transform.transform.storage[0] < 0;
}

void main() {
  group('RTL', () {
    testWidgets('the settings chevron and list item arrow point to the end', (
      tester,
    ) async {
      for (final rtl in [false, true]) {
        Widget wrap(Widget child) => rtl ? _rtl(child) : _stretched(child);
        await pumpAction(
          tester,
          DsSettingsRow(title: 'Язык', onTap: () {}),
          layout: wrap,
        );
        expect(_mirrored(tester, find.byType(DsIcon)), rtl);
        final row = tester.getRect(find.byType(DsSettingsRow));
        final chevron = tester.getRect(find.byType(DsIcon));
        expect(
          rtl ? chevron.left - row.left : row.right - chevron.right,
          16,
        );

        await pumpAction(
          tester,
          DsListItem(
            label: 'Раздел',
            icon: DsIcons.feedOutline,
            trailingIcon: DsIcons.arrowForward,
            onTap: () {},
          ),
          layout: wrap,
        );
        expect(_mirrored(tester, find.byType(DsIcon).last), rtl);
      }
    });

    testWidgets('the divider inset starts at the text on the right', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsListGroup(
          children: [
            for (final title in ['Один', 'Два'])
              DsSettingsRow(
                title: title,
                leadingIcon: DsIcons.person,
                onTap: () {},
              ),
          ],
        ),
        layout: _rtl,
      );
      final divider = tester.getRect(_dividers(tester));
      expect(divider.right, 440 - (16 + 28 + 12));
      expect(divider.left, 16);
      expect(
        tester.getRect(find.text('Два')).right,
        divider.right,
      );
    });
  });

  group('DsListGroup', () {
    testWidgets('a wrapper implementing DsGroupedRow sets the inset', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsListGroup(
          children: [
            _WrappedRow(title: 'Один'),
            _WrappedRow(title: 'Два'),
          ],
        ),
        layout: _stretched,
      );
      expect(tester.getRect(_dividers(tester)).left, 16 + 28 + 12);
    });

    testWidgets('an empty group draws nothing', (tester) async {
      await pumpAction(
        tester,
        const DsListGroup(header: 'Заголовок', children: []),
        layout: _stretched,
      );
      expect(tester.getSize(find.byType(DsListGroup)).height, 0);
      expect(find.text('Заголовок'), findsNothing);
    });

    testWidgets('first and last rows round their focus ring to the group', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsListGroup(
          children: [
            for (final title in ['Один', 'Два', 'Три'])
              DsSettingsRow(title: title, onTap: () {}),
          ],
        ),
        layout: _stretched,
      );
      BorderRadiusGeometry? radiusOf(String title) {
        final material = tester.widget<Material>(
          find
              .ancestor(of: find.text(title), matching: find.byType(Material))
              .first,
        );
        final shape = material.shape;
        return shape is RoundedRectangleBorder ? shape.borderRadius : null;
      }

      const corner = Radius.circular(DsShape.large);
      expect(radiusOf('Один'), const BorderRadius.vertical(top: corner));
      expect(radiusOf('Два'), BorderRadius.zero);
      expect(radiusOf('Три'), const BorderRadius.vertical(bottom: corner));
    });
  });

  group('DsSliverListGroup', () {
    testWidgets('builds rows lazily with dividers between them', (
      tester,
    ) async {
      final built = <int>{};
      await pumpAction(
        tester,
        CustomScrollView(
          slivers: [
            DsSliverListGroup(
              header: 'Сеансы',
              itemCount: 200,
              itemBuilder: (context, index) {
                built.add(index);
                return DsSettingsRow(
                  title: 'Сеанс $index',
                  accessory: DsSettingsAccessory.none,
                );
              },
            ),
          ],
        ),
        layout: (child) => child,
      );
      expect(find.text('Сеансы'), findsOneWidget);
      expect(built.length, lessThan(40));
      final first = tester.getRect(find.text('Сеанс 0'));
      final second = tester.getRect(find.text('Сеанс 1'));
      // 56 per row plus a 1 dp divider.
      expect(second.top - first.top, 57);
      expect(_dividers(tester), findsWidgets);
    });

    testWidgets('without rows it draws nothing', (tester) async {
      await pumpAction(
        tester,
        CustomScrollView(
          slivers: [
            DsSliverListGroup(
              itemCount: 0,
              itemBuilder: (context, index) => const SizedBox(),
            ),
          ],
        ),
        layout: (child) => child,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(DsSettingsRow), findsNothing);
    });
  });

  group('DsSettingsRow', () {
    testWidgets('Enter and Space activate a focused row', (tester) async {
      var taps = 0;
      final toggles = <bool>[];
      await pumpAction(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DsSettingsRow(title: 'Язык', onTap: () => taps++),
            DsSettingsRow(
              title: 'Уведомления',
              accessory: DsSettingsAccessory.toggle,
              onSwitchChanged: toggles.add,
            ),
          ],
        ),
        layout: (child) => child,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(taps, 2);
      // The switch row is one focus stop: the row itself.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(toggles, [true, true]);
    });

    testWidgets('no chevron without onTap; hidden badge leaves no gap', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsSettingsRow(title: 'Строка', badge: DsBadge.count(0)),
        layout: _stretched,
      );
      expect(find.byType(DsIcon), findsNothing);
      expect(find.byType(DsBadge), findsNothing);
      // The copy column takes the whole content width.
      expect(
        tester
            .getRect(
              find
                  .ancestor(
                    of: find.text('Строка'),
                    matching: find.byType(Column),
                  )
                  .first,
            )
            .width,
        440 - 32,
      );
    });

    testWidgets('a switch row without onSwitchChanged draws it disabled', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsSettingsRow(
          title: 'Уведомления',
          accessory: DsSettingsAccessory.toggle,
        ),
        layout: _stretched,
      );
      expect(
        tester.widget<DsSwitch>(find.byType(DsSwitch)).availability,
        DsFieldAvailability.disabled,
      );
    });

    testWidgets('valueMaxLines null lets a long value wrap', (tester) async {
      const value = 'e3b0c442-98fc-1c14-9afb-f4c8996fb924 user@example.com';
      for (final (maxLines, wraps) in [(1, false), (null, true)]) {
        await pumpAction(
          tester,
          DsSettingsRow(
            title: 'ID',
            value: value,
            valueMaxLines: maxLines,
            accessory: DsSettingsAccessory.none,
          ),
          width: 320,
          layout: _stretched,
        );
        final text = tester.getSize(find.text(value));
        expect(text.height > 24, wraps);
        expect(isEllipsized(tester, value), !wraps);
      }
    });

    testWidgets('a static loading row announces loading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsSettingsRow(
          title: 'Русский',
          accessory: DsSettingsAccessory.check,
          loading: true,
        ),
        layout: _stretched,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Русский')).value,
        'Loading',
      );
      handle.dispose();
    });
  });

  group('DsListItem', () {
    testWidgets('a static item reports no selection; hidden badge no gap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsListItem(
          label: 'Раздел',
          icon: DsIcons.feedOutline,
          badge: DsBadge.count(0),
        ),
        layout: _stretched,
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Раздел'))
            .flagsCollection
            .isSelected,
        Tristate.none,
      );
      expect(find.byType(DsBadge), findsNothing);
      handle.dispose();
    });
  });

  group('DsListFooter', () {
    testWidgets('loading and error texts are live regions', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsListFooter.loading(text: 'Загружаем ещё…'),
        layout: _stretched,
      );
      expect(
        tester
            .getSemantics(find.text('Загружаем ещё…'))
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      var retries = 0;
      await pumpAction(
        tester,
        DsListFooter.error(
          message: 'Не удалось загрузить',
          retryLabel: 'Повторить',
          onRetry: () => retries++,
        ),
        layout: _stretched,
      );
      expect(
        tester
            .getSemantics(find.text('Не удалось загрузить'))
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      expect(
        tester.widget<Text>(find.text('Не удалось загрузить')).style?.color,
        _scheme(tester).error,
      );
      await tester.tap(find.text('Повторить'));
      expect(retries, 1);
      await pumpAction(
        tester,
        const DsListFooter.end(text: 'Конец'),
        layout: _stretched,
      );
      expect(
        tester.getSemantics(find.text('Конец')).flagsCollection.isLiveRegion,
        isFalse,
      );
      handle.dispose();
    });
  });
}
