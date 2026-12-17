import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _event = 'На Көк-Жайлау вместе';

NotificationItem _item(
  NotificationType type, {
  bool read = false,
  String? event = _event,
  VoidCallback? onTap,
}) => NotificationItem(
  type: type,
  title: switch (type) {
    NotificationType.reminder => 'Подтвердите участие',
    NotificationType.update => 'Место сбора изменилось',
    NotificationType.invitation => 'Вас приглашают на встречу',
    NotificationType.request => 'Заявка одобрена',
    NotificationType.chat => 'Новое сообщение в чате',
    NotificationType.account => 'Вход с нового устройства',
  },
  eventTitle: event,
  message: 'Встреча начнётся через час. Организатор ждёт вашего ответа.',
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
    await pumpProduct(tester, _item(NotificationType.reminder));
    expect(fillOf(tester), theme.colorScheme.surfaceContainer);
    expect(
      tester.widget<Text>(find.text('Подтвердите участие')).style?.fontSize,
      theme.textTheme.titleMedium?.fontSize,
    );
    expect(
      find.descendant(of: item, matching: find.byType(DecoratedBox)),
      findsOneWidget,
    );
    final icon = tester.widget<DsIcon>(find.byType(DsIcon));
    expect(icon.icon, DsIcons.clock);
    // Padding 16.
    expect(
      tester.getTopLeft(find.byType(DsIcon)) - tester.getTopLeft(item),
      const Offset(16, 16),
    );
  });

  testWidgets('read: Surface, label/large, no dot', (tester) async {
    await pumpProduct(tester, _item(NotificationType.update, read: true));
    expect(fillOf(tester), theme.colorScheme.surface);
    expect(
      tester.widget<Text>(find.text('Место сбора изменилось')).style?.fontSize,
      theme.textTheme.labelLarge?.fontSize,
    );
    expect(
      find.descendant(of: item, matching: find.byType(DecoratedBox)),
      findsNothing,
    );
  });

  test('a glyph per BRQ-10 group', () {
    expect(
      {for (final type in NotificationType.values) type: type.icon},
      {
        NotificationType.reminder: DsIcons.clock,
        NotificationType.update: DsIcons.mapPin,
        NotificationType.invitation: DsIcons.person,
        NotificationType.request: DsIcons.info,
        NotificationType.chat: DsIcons.chatsOutline,
        NotificationType.account: DsIcons.settings,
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
      _item(NotificationType.invitation, event: '', onTap: () => taps++),
    );
    expect(find.text(_event), findsNothing);
    await tester.tap(item);
    expect(taps, 1);
    // One button that reads the texts and the unread state.
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('приглашают.*Не прочитано', dotAll: true)),
    );
    expect(node, isSemantics(hasTapAction: true, isButton: true));
    await pumpProduct(
      tester,
      _item(NotificationType.invitation, read: true, onTap: () {}),
    );
    expect(find.bySemanticsLabel(RegExp('Не прочитано')), findsNothing);
    handle.dispose();
  });

  testWidgets('without onTap the item is static; unbounded 560', (
    tester,
  ) async {
    await pumpProduct(tester, _item(NotificationType.chat), width: null);
    expect(find.byType(DsPressable), findsNothing);
    expect(tester.getSize(item).width, DsSize.productPanelWidth);
  });

  testWidgets('RTL and 320 × 2 Kazakh do not overflow', (tester) async {
    await pumpProduct(
      tester,
      _item(NotificationType.reminder, onTap: () {}),
      direction: TextDirection.rtl,
    );
    expect(
      tester.getTopRight(item).dx - tester.getTopRight(find.byType(DsIcon)).dx,
      16,
    );
    await pumpProduct(
      tester,
      const NotificationItem(
        type: NotificationType.reminder,
        title: 'Қатысуды растаңыз',
        eventTitle: 'Көк-Жайлауға бірге',
        message:
            'Кездесу бір сағаттан кейін басталады. '
            'Ұйымдастырушы жауабыңызды күтеді.',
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
        _item(NotificationType.reminder, onTap: () {}),
        _item(NotificationType.update, read: true, onTap: () {}),
        _item(NotificationType.invitation, onTap: () {}),
      ],
    ),
    width: 560,
  );
}
