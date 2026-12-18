import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _event = 'Профиль';

NotificationItem _item(
  NotificationType type, {
  bool read = false,
  String? event = _event,
  VoidCallback? onTap,
}) => NotificationItem(
  type: type,
  title: switch (type) {
    NotificationType.system => 'Приложение обновлено',
    NotificationType.security => 'Вход с нового устройства',
    NotificationType.account => 'Профиль изменён',
    NotificationType.general => 'Новое сообщение',
  },
  eventTitle: event,
  message: 'Мы обновили приложение. Подробности в настройках.',
  time: '5 минут назад',
  read: read,
  onTap: onTap,
);

void main() {
  usePackageAssets();
  final theme = DsTheme.light();
  final item = find.byType(NotificationItem);

  Color? fillOf(WidgetTester tester) {
    final ink = tester.widget<Ink>(
      find.descendant(of: item, matching: find.byType(Ink)),
    );
    return (ink.decoration as BoxDecoration?)?.color;
  }

  testWidgets('unread: Surface Container, title/medium, Primary dot', (
    tester,
  ) async {
    await pumpProduct(tester, _item(NotificationType.system));
    expect(fillOf(tester), theme.colorScheme.surfaceContainer);
    expect(
      tester.widget<Text>(find.text('Приложение обновлено')).style?.fontSize,
      theme.textTheme.titleMedium?.fontSize,
    );
    expect(
      find.descendant(of: item, matching: find.byType(DecoratedBox)),
      findsOneWidget,
    );
    final icon = tester.widget<DsIcon>(find.byType(DsIcon));
    expect(icon.icon, DsIcons.info);
    // Padding 16.
    expect(
      tester.getTopLeft(find.byType(DsIcon)) - tester.getTopLeft(item),
      const Offset(16, 16),
    );
  });

  testWidgets('read: Surface, label/large, no dot', (tester) async {
    await pumpProduct(tester, _item(NotificationType.security, read: true));
    expect(fillOf(tester), theme.colorScheme.surface);
    expect(
      tester
          .widget<Text>(find.text('Вход с нового устройства'))
          .style
          ?.fontSize,
      theme.textTheme.labelLarge?.fontSize,
    );
    expect(
      find.descendant(of: item, matching: find.byType(DecoratedBox)),
      findsNothing,
    );
  });

  test('a glyph per kind', () {
    expect(
      {for (final type in NotificationType.values) type: type.icon},
      {
        NotificationType.system: DsIcons.info,
        NotificationType.security: DsIcons.settings,
        NotificationType.account: DsIcons.person,
        NotificationType.general: DsIcons.clock,
      },
    );
  });

  testWidgets('tap opens; unread is announced; no event hides the line', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpProduct(
      tester,
      _item(NotificationType.account, event: '', onTap: () => taps++),
    );
    expect(find.text(_event), findsNothing);
    await tester.tap(item);
    expect(taps, 1);
    // One button that reads the texts and the unread state.
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('изменён.*Не прочитано', dotAll: true)),
    );
    expect(node, isSemantics(hasTapAction: true, isButton: true));
    await pumpProduct(
      tester,
      _item(NotificationType.account, read: true, onTap: () {}),
    );
    expect(find.bySemanticsLabel(RegExp('Не прочитано')), findsNothing);
    handle.dispose();
  });

  testWidgets('without onTap the item is static; unbounded 560', (
    tester,
  ) async {
    await pumpProduct(tester, _item(NotificationType.general), width: null);
    expect(find.byType(DsPressable), findsNothing);
    expect(tester.getSize(item).width, DsSize.productPanelWidth);
  });

  testWidgets('RTL and 320 × 2 Kazakh do not overflow', (tester) async {
    await pumpProduct(
      tester,
      _item(NotificationType.system, onTap: () {}),
      direction: TextDirection.rtl,
    );
    expect(
      tester.getTopRight(item).dx - tester.getTopRight(find.byType(DsIcon)).dx,
      16,
    );
    await pumpProduct(
      tester,
      const NotificationItem(
        type: NotificationType.system,
        title: 'Қолданба жаңартылды',
        eventTitle: 'Профиль',
        message: 'Қолданбаны жаңарттық. Толығырақ параметрлерде.',
        time: '5 минут бұрын',
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'notification_item',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: [
        _item(NotificationType.system, onTap: () {}),
        _item(NotificationType.security, read: true, onTap: () {}),
        _item(NotificationType.account, onTap: () {}),
      ],
    ),
    width: 560,
  );
}
