import 'dart:ui' show Tristate;

import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

/// A stretched column, the way a screen gives a list its width.
Widget _stretched(Widget child) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [child],
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).dsColors;

/// Records how often a callback ran and with what.
class _Calls<T> {
  final List<T> values = [];
  void add(T value) => values.add(value);
}

void main() {
  group('DsSettingsRow', () {
    testWidgets('layout: min 56, padding 8 · 16, leading 28 / 20, gap 12', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsSettingsRow(
          title: 'Мой профиль',
          leadingIcon: DsIcons.person,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final row = tester.getRect(find.byType(DsSettingsRow));
      expect(row.height, 56);
      expect(row.width, 440);
      final icons = tester.widgetList<DsIcon>(find.byType(DsIcon));
      final leading = icons.first;
      expect(leading.icon, DsIcons.person);
      expect(leading.size, DsSize.settingsLeadingIcon);
      expect(leading.color, _scheme(tester).primary);
      final leadingRect = tester.getRect(find.byWidget(leading));
      expect(leadingRect.left - row.left, 16 + 4);
      final title = tester.getRect(find.text('Мой профиль'));
      expect(title.left - row.left, 16 + 28 + 12);
      final chevron = icons.last;
      expect(chevron.icon, DsIcons.arrowForward);
      expect(chevron.size, DsSize.settingsChevron);
      expect(chevron.color, _scheme(tester).outline);
      expect(row.right - tester.getRect(find.byWidget(chevron)).right, 16);
      expect(
        tester.widget<Text>(find.text('Мой профиль')).style?.fontSize,
        tester.element(find.byType(Material).first).dsText.bodyLarge?.fontSize,
      );
    });

    testWidgets('a leading tone draws the icon on a 32 tonal tile', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsSettingsRow(
          title: 'Язык',
          leadingIcon: DsIcons.text,
          leadingTone: DsSettingsLeadingTone.tertiary,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      final icon = tester.widget<DsIcon>(find.byType(DsIcon).first);
      expect(icon.color, scheme.onTertiaryContainer);
      final tile = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byType(DsIcon).first,
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (tile.decoration as ShapeDecoration).color,
        scheme.tertiaryContainer,
      );
      final tileRect = tester.getRect(
        find
            .ancestor(
              of: find.byType(DsIcon).first,
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(tileRect.size, const Size.square(DsSize.settingsLeadingTile));
      // The row keeps its 56 height.
      expect(tester.getRect(find.byType(DsSettingsRow)).height, 56);
    });

    testWidgets('grows for a description and for the switch', (tester) async {
      await pumpAction(
        tester,
        const DsSettingsRow(
          title: 'Заголовок',
          description: 'Дополнительное пояснение',
          accessory: DsSettingsAccessory.none,
        ),
        layout: _stretched,
      );
      expect(
        tester.getSize(find.byType(DsSettingsRow)).height,
        24 + 2 + 16 + 16,
      );
      final title = tester.getRect(find.text('Заголовок'));
      final description = tester.getRect(find.text('Дополнительное пояснение'));
      expect(description.top - title.bottom, 2);

      await pumpAction(
        tester,
        DsSettingsRow(
          title: 'Уведомления',
          accessory: DsSettingsAccessory.toggle,
          onSwitchChanged: (_) {},
        ),
        layout: _stretched,
      );
      expect(tester.getSize(find.byType(DsSettingsRow)).height, 48 + 16);
      expect(tester.getSize(find.byType(DsSwitch)), const Size(64, 48));
    });

    testWidgets('a navigation row fires once from anywhere on it', (
      tester,
    ) async {
      var taps = 0;
      await pumpAction(
        tester,
        DsSettingsRow(title: 'Язык', onTap: () => taps++),
        layout: _stretched,
      );
      await tester.tap(find.text('Язык'));
      await tester.tapAt(
        tester.getTopRight(find.byType(DsSettingsRow)) + const Offset(-4, 4),
      );
      expect(taps, 2);
    });

    testWidgets('the switch toggles alone and never fires the row', (
      tester,
    ) async {
      final toggles = _Calls<bool>();
      var taps = 0;
      await pumpAction(
        tester,
        DsSettingsRow(
          title: 'Уведомления',
          accessory: DsSettingsAccessory.toggle,
          onSwitchChanged: toggles.add,
          onTap: () => taps++,
        ),
        layout: _stretched,
      );
      await tester.tap(find.byType(DsSwitch));
      expect(toggles.values, [true]);
      expect(taps, 0);
      await tester.tap(find.text('Уведомления'));
      expect(toggles.values, [true]);
      expect(taps, 1);
    });

    testWidgets('without onTap the whole switch row toggles, once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final toggles = _Calls<bool>();
      await pumpAction(
        tester,
        DsSettingsRow(
          title: 'Уведомления',
          accessory: DsSettingsAccessory.toggle,
          selected: true,
          onSwitchChanged: toggles.add,
        ),
        layout: _stretched,
      );
      await tester.tap(find.text('Уведомления'));
      await tester.tap(find.byType(DsSwitch));
      expect(toggles.values, [false, false]);
      expect(
        find.bySemanticsLabel('Уведомления'),
        findsOneWidget,
        reason: 'the row is the only node',
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Уведомления')),
        matchesSemantics(
          label: 'Уведомления',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasToggledState: true,
          isToggled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('check rows select and announce the selection', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      String? value = 'ru';
      await pumpAction(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final code in ['kk', 'ru', 'en'])
                DsSettingsRow(
                  title: code,
                  accessory: DsSettingsAccessory.check,
                  selected: value == code,
                  onTap: () => setState(() => value = code),
                ),
            ],
          ),
        ),
        layout: (child) => child,
      );
      expect(find.byType(DsIcon), findsOneWidget);
      await tester.tap(find.text('en'));
      await tester.pump();
      expect(value, 'en');
      final check = tester.getRect(find.byType(DsIcon));
      expect(check.center.dy, tester.getCenter(find.text('en')).dy);
      expect(
        tester.getSemantics(find.bySemanticsLabel('en')),
        matchesSemantics(
          label: 'en',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSelectedState: true,
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('kk'))
            .flagsCollection
            .isSelected,
        Tristate.isFalse,
      );
      handle.dispose();
    });

    testWidgets('a loading row ignores taps and shows the 20 dp spinner', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpAction(
        tester,
        DsSettingsRow(
          title: 'Русский',
          accessory: DsSettingsAccessory.check,
          selected: true,
          loading: true,
          onTap: () => taps++,
        ),
        layout: _stretched,
      );
      await tester.tap(find.text('Русский'));
      expect(taps, 0);
      expect(find.byType(DsIcon), findsNothing);
      expect(
        tester.getSize(find.byType(CircularProgressIndicator)),
        const Size.square(DsSize.progressCircular),
      );
      expect(find.bySemanticsLabel('Русский'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Русский')).value,
        'Loading',
      );
      handle.dispose();
    });

    testWidgets('disabled ignores input, also on the switch', (tester) async {
      final toggles = _Calls<bool>();
      var taps = 0;
      for (final accessory in DsSettingsAccessory.values) {
        await pumpAction(
          tester,
          DsSettingsRow(
            title: 'Строка',
            accessory: accessory,
            enabled: false,
            onSwitchChanged: toggles.add,
            onTap: () => taps++,
          ),
          layout: _stretched,
        );
        await tester.tap(find.text('Строка'));
        if (accessory == DsSettingsAccessory.toggle) {
          await tester.tap(find.byType(DsSwitch), warnIfMissed: false);
        }
        expect(
          tester
              .widget<Opacity>(
                find.ancestor(
                  of: find.text('Строка'),
                  matching: find.byType(Opacity),
                ),
              )
              .opacity,
          DsState.disabledContent,
        );
      }
      expect(taps, 0);
      expect(toggles.values, isEmpty);
    });

    testWidgets('destructive tone draws the icon and title in Error', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsSettingsRow(
          title: 'Удалить аккаунт',
          leadingIcon: DsIcons.trash,
          accessory: DsSettingsAccessory.none,
          tone: DsActionTone.destructive,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      expect(
        tester.widget<DsIcon>(find.byType(DsIcon)).color,
        scheme.error,
      );
      expect(
        tester.widget<Text>(find.text('Удалить аккаунт')).style?.color,
        scheme.error,
      );
    });

    testWidgets('value and badge; announces title, description and value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsSettingsRow(
          title: 'Сообщения',
          description: 'Новые',
          value: '2',
          badge: const DsBadge.count(5),
          onTap: () {},
        ),
        layout: _stretched,
      );
      final value = tester.getRect(find.text('2'));
      final badge = tester.getRect(find.byType(DsBadge));
      expect(badge.left - value.right, 12);
      expect(
        tester.widget<Text>(find.text('2')).style?.color,
        _scheme(tester).onSurfaceVariant,
      );
      expect(
        find.bySemanticsLabel(RegExp('Сообщения\nНовые\n2\n5')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('no overflow at 320 and 1440 with text scale 2', (
      tester,
    ) async {
      for (final width in [320.0, 1440.0]) {
        await pumpAction(
          tester,
          DsListGroup(
            header: longLabel,
            footer: longLabel,
            children: [
              DsSettingsRow(
                title: longLabel,
                description: longLabel,
                leadingIcon: DsIcons.bell,
                value: longLabel,
                badge: const DsBadge.count(120),
                onTap: () {},
              ),
              DsSettingsRow(
                title: longLabel,
                accessory: DsSettingsAccessory.toggle,
                onSwitchChanged: (_) {},
              ),
              DsListAction(
                title: longLabel,
                icon: DsIcons.camera,
                onPressed: () {},
              ),
            ],
          ),
          width: width,
          textScale: 2,
          layout: (child) => SingleChildScrollView(child: child),
        );
        expect(tester.takeException(), isNull, reason: '$width');
        // The value ellipsizes within half the row; titles wrap.
        final valueText = find.text(longLabel).at(3);
        expect(
          tester.renderObject<RenderParagraph>(valueText).didExceedMaxLines,
          isTrue,
        );
        expect(
          tester.getSize(valueText).width,
          lessThanOrEqualTo((width - 32) / 2),
        );
      }
    });
  });

  group('DsListAction', () {
    testWidgets('Primary or Error icon and text, up to two lines', (
      tester,
    ) async {
      for (final tone in DsActionTone.values) {
        var taps = 0;
        await pumpAction(
          tester,
          DsListAction(
            title: 'Изменить фото профиля',
            icon: DsIcons.camera,
            tone: tone,
            onPressed: () => taps++,
          ),
          layout: _stretched,
        );
        final scheme = _scheme(tester);
        final color = tone == DsActionTone.destructive
            ? scheme.error
            : scheme.primary;
        expect(tester.widget<DsIcon>(find.byType(DsIcon)).color, color);
        final text = tester.widget<Text>(find.text('Изменить фото профиля'));
        expect(text.style?.color, color);
        expect(text.maxLines, 2);
        expect(tester.getSize(find.byType(DsListAction)).height, 56);
        await tester.tap(find.byType(DsListAction));
        expect(taps, 1);
      }
    });

    testWidgets('null onPressed is disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsListAction(title: 'Выйти', onPressed: null),
        layout: _stretched,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Выйти')),
        matchesSemantics(
          label: 'Выйти',
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });
  });

  group('DsListItem', () {
    testWidgets('layout: min 48, padding 8 · 12, gap 12, Corner 12', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsListItem(
          label: 'Раздел',
          icon: DsIcons.feedOutline,
          trailingIcon: DsIcons.arrowForward,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final row = tester.getRect(find.byType(DsListItem));
      expect(row.height, 48);
      final icons = find.byType(DsIcon);
      final leading = tester.getRect(icons.first);
      expect(leading.size, const Size.square(24));
      expect(leading.left - row.left, 12);
      expect(tester.getRect(find.text('Раздел')).left - leading.right, 12);
      expect(row.right - tester.getRect(icons.last).right, 12);
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(DsListItem),
          matching: find.byType(Material),
        ),
      );
      expect(material.shape, DsShape.shapeMedium);
    });

    testWidgets('selected uses the filled icon and Primary', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsListItem(
          label: 'Лента',
          description: 'Дополнительная информация',
          icon: DsIcons.feedOutline,
          selectedIcon: DsIcons.feedFilled,
          selected: true,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      final icon = tester.widget<DsIcon>(find.byType(DsIcon));
      expect(icon.icon, DsIcons.feedFilled);
      expect(icon.color, scheme.primary);
      expect(
        tester.widget<Text>(find.text('Лента')).style?.color,
        scheme.primary,
      );
      expect(tester.getSize(find.byType(DsListItem)).height, 56);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(RegExp('^Лента')))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      handle.dispose();
    });

    testWidgets('disabled ignores taps', (tester) async {
      var taps = 0;
      await pumpAction(
        tester,
        DsListItem(
          label: 'Раздел',
          icon: DsIcons.feedOutline,
          enabled: false,
          onTap: () => taps++,
        ),
        layout: _stretched,
      );
      await tester.tap(find.text('Раздел'));
      expect(taps, 0);
    });
  });

  group('DsListGroup', () {
    for (final count in [1, 2, 5]) {
      testWidgets('$count rows: dividers between rows only', (tester) async {
        await pumpAction(
          tester,
          DsListGroup(
            children: [
              for (var i = 0; i < count; i++)
                DsSettingsRow(
                  title: 'Строка $i',
                  leadingIcon: DsIcons.person,
                  onTap: () {},
                ),
            ],
          ),
          layout: _stretched,
        );
        final dividers = find.descendant(
          of: find.byType(DsListGroup),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ColoredBox &&
                widget.color == _scheme(tester).outlineVariant,
          ),
        );
        expect(dividers, findsNWidgets(count - 1));
        expect(
          tester.getSize(find.byType(DsListGroup)).height,
          56 * count + (count - 1),
        );
        if (count > 1) {
          final divider = tester.getRect(dividers.first);
          expect(divider.left, 16 + 28 + 12);
          expect(divider.right, 440 - 16);
          expect(divider.height, 1);
        }
      });
    }

    testWidgets('divider without leading starts at 16; corners clipped', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsListGroup(
          header: 'Настройки',
          footer: 'Пояснение',
          children: [
            DsSettingsRow(title: 'Один'),
            DsSettingsRow(title: 'Два'),
          ],
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      final divider = tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == scheme.outlineVariant,
        ),
      );
      expect(divider.left, 16);
      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clip.borderRadius, DsShape.radiusLarge);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox &&
              widget.color == scheme.surfaceContainerLow,
        ),
        findsOneWidget,
      );
      final rows = tester.getRect(find.byType(ClipRRect));
      expect(rows.top - tester.getRect(find.text('Настройки')).bottom, 8);
      expect(tester.getRect(find.text('Пояснение')).top - rows.bottom, 8);
      expect(tester.getRect(find.text('Настройки')).left, 16);
    });
  });

  group('DsListView', () {
    testWidgets('16 insets, 24 between groups, hugging', (tester) async {
      await pumpAction(
        tester,
        const DsListView(
          groups: [
            DsListGroup(children: [DsSettingsRow(title: 'Один')]),
            DsListGroup(children: [DsSettingsRow(title: 'Два')]),
          ],
        ),
        layout: (child) => SingleChildScrollView(child: child),
      );
      final groups = find.byType(DsListGroup);
      final first = tester.getRect(groups.first);
      final second = tester.getRect(groups.last);
      expect(first.topLeft, const Offset(16, 16));
      expect(first.width, 440 - 32);
      expect(second.top - first.bottom, 24);
      expect(
        tester.getSize(find.byType(DsListView)).height,
        16 + 56 + 24 + 56 + 16,
      );
    });
  });

  group('DsListFooter', () {
    testWidgets('load more and retry call back; loading and end are text', (
      tester,
    ) async {
      var loads = 0;
      var retries = 0;
      await pumpAction(
        tester,
        DsListFooter.loadMore(
          label: 'Показать ещё',
          onPressed: () => loads++,
        ),
        layout: _stretched,
      );
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).type,
        DsButtonType.outlined,
      );
      await tester.tap(find.text('Показать ещё'));
      expect(loads, 1);
      expect(tester.getSize(find.byType(DsListFooter)).height, 16 + 48 + 16);

      await pumpAction(
        tester,
        DsListFooter.error(
          message: 'Не удалось загрузить',
          retryLabel: 'Попробовать снова',
          onRetry: () => retries++,
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      expect(
        tester.widget<Text>(find.text('Не удалось загрузить')).style?.color,
        scheme.error,
      );
      await tester.tap(find.text('Попробовать снова'));
      expect(retries, 1);
      final message = tester.getRect(find.text('Не удалось загрузить'));
      expect(tester.getRect(find.byType(DsButton)).top - message.bottom, 12);

      await pumpAction(
        tester,
        const DsListFooter.loading(text: 'Загружаем ещё…'),
        layout: _stretched,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Загружаем ещё…'), findsOneWidget);

      await pumpAction(
        tester,
        const DsListFooter.end(text: 'Ты посмотрел все встречи'),
        layout: _stretched,
      );
      expect(find.byType(DsButton), findsNothing);
      expect(tester.getSize(find.byType(DsListFooter)).height, 16 + 20 + 16);
    });
  });
}
