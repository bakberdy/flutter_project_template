import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _text = 'Привет! Встречаемся у Медеу в 08:00.';

MessageBubble _incoming({
  String? label,
  VoidCallback? onActions,
  bool removed = false,
}) => MessageBubble(
  direction: MessageDirection.incoming,
  author: 'Айдана',
  authorLabel: label,
  message: removed ? 'Сообщение удалено модератором' : _text,
  time: '08:14',
  removed: removed,
  onActions: onActions,
);

MessageBubble _outgoing(
  MessageDelivery delivery, {
  VoidCallback? onRetry,
  bool retryLoading = false,
}) => MessageBubble(
  direction: MessageDirection.outgoing,
  message: _text,
  time: '08:14',
  delivery: delivery,
  retryLabel: 'Отправить повторно',
  onRetry: onRetry ?? () {},
  retryLoading: retryLoading,
);

void main() {
  usePackageAssets();
  final theme = DsTheme.light();
  final scheme = theme.colorScheme;
  final bubble = find.byType(MessageBubble);

  ShapeDecoration fillOf(WidgetTester tester) =>
      tester
              .widget<DecoratedBox>(
                find
                    .descendant(of: bubble, matching: find.byType(DecoratedBox))
                    .first,
              )
              .decoration
          as ShapeDecoration;

  testWidgets('incoming: start, Surface Container High, author and label', (
    tester,
  ) async {
    await pumpProduct(tester, _incoming(label: 'Организатор'));
    expect(fillOf(tester).color, scheme.surfaceContainerHigh);
    expect(fillOf(tester).shape, DsShape.shapeLarge);
    expect(find.text('Айдана'), findsOneWidget);
    expect(find.byType(DsStatusLabel), findsOneWidget);
    expect(find.byType(DsIcon), findsNothing);
    final box = tester.getRect(
      find.descendant(of: bubble, matching: find.byType(DecoratedBox)).first,
    );
    expect(box.left, tester.getTopLeft(bubble).dx);
    expect(box.width, lessThanOrEqualTo(DsSize.messageBubbleMaxWidth));
    expect(
      tester.widget<Text>(find.text(_text)).style?.color,
      scheme.onSurface,
    );
  });

  testWidgets('outgoing: end, Primary, delivery glyph, no author', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const glyphs = {
      MessageDelivery.sending: (DsIcons.clock, 'Отправляется'),
      MessageDelivery.sent: (DsIcons.check, 'Отправлено'),
      MessageDelivery.failed: (DsIcons.error, 'Не отправлено'),
    };
    for (final MapEntry(key: delivery, value: (glyph, label))
        in glyphs.entries) {
      await pumpProduct(tester, _outgoing(delivery));
      expect(fillOf(tester).color, scheme.primary, reason: '$delivery');
      final icon = tester.widget<DsIcon>(find.byType(DsIcon));
      expect(icon.icon, glyph);
      expect(icon.size, DsSize.iconSmall);
      expect(icon.color, scheme.onPrimary);
      expect(find.bySemanticsLabel(RegExp(label)), findsOneWidget);
      final box = tester.getRect(
        find.descendant(of: bubble, matching: find.byType(DecoratedBox)).first,
      );
      expect(box.right, tester.getTopRight(bubble).dx);
    }
    handle.dispose();
  });

  testWidgets('failed: retry under the bubble; others have none', (
    tester,
  ) async {
    var retries = 0;
    await pumpProduct(
      tester,
      _outgoing(MessageDelivery.failed, onRetry: () => retries++),
    );
    final button = find.byType(DsButton);
    expect(button, findsOneWidget);
    final box = tester.getRect(
      find.descendant(of: bubble, matching: find.byType(DecoratedBox)).first,
    );
    expect(tester.getTopLeft(button).dy, greaterThan(box.bottom));
    await tester.tap(button);
    expect(retries, 1);
    await pumpProduct(tester, _outgoing(MessageDelivery.sent));
    expect(find.byType(DsButton), findsNothing);
  });

  testWidgets('retryLoading: the Retry button stays and loads, taps ignored', (
    tester,
  ) async {
    var retries = 0;
    await pumpProduct(
      tester,
      _outgoing(MessageDelivery.failed, onRetry: () => retries++),
    );
    final idle = tester.getSize(find.byType(DsButton));
    await pumpProduct(
      tester,
      _outgoing(
        MessageDelivery.sending,
        onRetry: () => retries++,
        retryLoading: true,
      ),
    );
    final button = find.byType(DsButton);
    expect(button, findsOneWidget);
    expect(tester.widget<DsButton>(button).loading, isTrue);
    expect(
      find.descendant(
        of: button,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(tester.getSize(button), idle);
    await tester.tap(button, warnIfMissed: false);
    expect(retries, 0);
  });

  test('Read is not a delivery state (BRQ-09 4.7)', () {
    expect(MessageDelivery.values.map((value) => value.name), [
      'sending',
      'sent',
      'failed',
    ]);
  });

  testWidgets('long press opens the actions, also for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var opened = 0;
    await pumpProduct(tester, _incoming(onActions: () => opened++));
    await tester.longPress(find.text(_text));
    expect(opened, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('Айдана'))),
      isSemantics(hasLongPressAction: true, hint: 'Действия с сообщением'),
    );
    handle.dispose();
  });

  testWidgets('secondary click and Shift+F10 / menu key open the actions', (
    tester,
  ) async {
    var opened = 0;
    await pumpProduct(tester, _incoming(onActions: () => opened++));
    await tester.tap(find.text(_text), buttons: kSecondaryButton);
    expect(opened, 1);
    // A Tab stop with a focus ring.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final ring = tester.widget<DecoratedBox>(
      find.descendant(of: bubble, matching: find.byType(DecoratedBox)).first,
    );
    expect(
      (ring.decoration as ShapeDecoration).shape,
      DsShape.shapeLarge.copyWith(
        side: BorderSide(
          color: DsTheme.light().colorScheme.primary,
          width: DsFocus.width,
        ),
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(opened, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    expect(opened, 3);
  });

  testWidgets('failed delivery is a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _outgoing(MessageDelivery.failed));
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('Не отправлено'))),
      isSemantics(isLiveRegion: true),
    );
    await pumpProduct(tester, _outgoing(MessageDelivery.sent));
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('Отправлено'))),
      isNot(isSemantics(isLiveRegion: true)),
    );
    handle.dispose();
  });

  testWidgets('removed: muted, no actions', (tester) async {
    var opened = 0;
    await pumpProduct(
      tester,
      _incoming(removed: true, onActions: () => opened++),
    );
    expect(fillOf(tester).color, scheme.surfaceContainer);
    expect(
      tester
          .widget<Text>(find.text('Сообщение удалено модератором'))
          .style
          ?.color,
      scheme.onSurfaceVariant,
    );
    await tester.longPress(find.text('Сообщение удалено модератором'));
    expect(opened, 0);
  });

  testWidgets('RTL mirrors the sides; 320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(
      tester,
      _outgoing(MessageDelivery.sent),
      direction: TextDirection.rtl,
    );
    final box = tester.getRect(
      find.descendant(of: bubble, matching: find.byType(DecoratedBox)).first,
    );
    expect(box.left, tester.getTopLeft(bubble).dx);
    await pumpProduct(
      tester,
      const MessageBubble(
        direction: MessageDirection.incoming,
        author: 'Айдана Қасымқызы',
        authorLabel: 'Ұйымдастырушы',
        message: 'Сәлем! Медеуде сағат 08:00-де кездесеміз, кешікпеңіздер.',
        time: '08:14',
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'message_bubble',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: [
        _incoming(label: 'Организатор'),
        _outgoing(MessageDelivery.sending),
        _outgoing(MessageDelivery.sent),
        _outgoing(MessageDelivery.failed),
        _incoming(removed: true),
      ],
    ),
  );
}
