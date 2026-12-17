import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _event = 'На Көк-Жайлау вместе';

/// Copy in the «вы» register (decision A3); Expired opens the event, never
/// a private message (decision A2).
(String, String, String) _copyOf(AttendanceStatus status) => switch (status) {
  AttendanceStatus.pending => (
    'Встреча через 60 минут',
    'Подтвердите участие, чтобы организатор знал, кого ждать.',
    'Да, я иду',
  ),
  AttendanceStatus.confirmed => (
    'Вы идёте на встречу',
    'Организатор получил подтверждение. До встречи у Медеу!',
    'Открыть встречу',
  ),
  AttendanceStatus.expired => (
    'Время ответа истекло',
    'Подтвердить участие уже нельзя.',
    'Открыть встречу',
  ),
};

AttendanceConfirmation _prompt(
  AttendanceStatus status, {
  String? primary,
  String? secondary = 'Не смогу прийти',
  VoidCallback? onPrimary,
  VoidCallback? onSecondary,
}) {
  final (title, body, action) = _copyOf(status);
  return AttendanceConfirmation(
    status: status,
    title: title,
    eventTitle: _event,
    body: body,
    deadline: 'Ответить до 08:00',
    primaryLabel: primary ?? action,
    onPrimary: onPrimary ?? () {},
    secondaryLabel: secondary,
    onSecondary: onSecondary ?? () {},
  );
}

void main() {
  usePackageAssets();
  final theme = DsTheme.light();
  final prompt = find.byType(AttendanceConfirmation);

  testWidgets('pending: Figma frame, deadline pill and two buttons', (
    tester,
  ) async {
    var confirm = 0;
    var leave = 0;
    await pumpProduct(
      tester,
      _prompt(
        AttendanceStatus.pending,
        onPrimary: () => confirm++,
        onSecondary: () => leave++,
      ),
      width: 358,
    );
    final frame = tester.widget<DecoratedBox>(
      find.descendant(of: prompt, matching: find.byType(DecoratedBox)).first,
    );
    final decoration = frame.decoration as ShapeDecoration;
    expect(decoration.color, theme.colorScheme.surfaceContainer);
    expect(
      tester.getTopLeft(find.byType(DsIcon).first).dx -
          tester.getTopLeft(prompt).dx,
      24,
    );
    expect(
      tester.getSize(find.byType(DsIcon).first),
      const Size.square(DsSize.iconLarge),
    );
    expect(find.text('Ответить до 08:00'), findsOneWidget);
    final buttons = tester.widgetList<DsButton>(find.byType(DsButton)).toList();
    expect(buttons.map((button) => button.type), [
      DsButtonType.primary,
      DsButtonType.outlined,
    ]);
    expect(
      buttons.map((button) => button.size),
      everyElement(DsButtonSize.small),
    );
    // Full width.
    expect(tester.getSize(find.byType(DsButton).first).width, 358 - 48);
    await tester.tap(find.text('Да, я иду'));
    await tester.tap(find.text('Не смогу прийти'));
    expect((confirm, leave), (1, 1));
    expect(
      tester
          .widget<Text>(find.text(_copyOf(AttendanceStatus.pending).$1))
          .style
          ?.fontSize,
      theme.textTheme.titleLarge?.fontSize,
    );
  });

  testWidgets('other statuses: one button, no deadline, glyph per status', (
    tester,
  ) async {
    const glyphs = {
      AttendanceStatus.confirmed: DsIcons.statusSuccess,
      AttendanceStatus.expired: DsIcons.warning,
    };
    for (final MapEntry(key: status, value: glyph) in glyphs.entries) {
      await pumpProduct(tester, _prompt(status), width: 358);
      expect(find.byType(DsButton), findsOneWidget, reason: '$status');
      expect(find.text('Ответить до 08:00'), findsNothing);
      expect(find.text('Не смогу прийти'), findsNothing);
      expect(
        tester.widget<DsIcon>(find.byType(DsIcon).first).icon,
        glyph,
      );
    }
    // Expired never offers a private message.
    expect(find.text('Открыть встречу'), findsOneWidget);
  });

  testWidgets('missing label or callback hides the button; unbounded 358', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _prompt(AttendanceStatus.pending, primary: '', secondary: null),
      width: null,
    );
    expect(find.byType(DsButton), findsNothing);
    expect(tester.getSize(prompt).width, 358);
    final (title, body, action) = _copyOf(AttendanceStatus.pending);
    await pumpProduct(
      tester,
      AttendanceConfirmation(
        status: AttendanceStatus.pending,
        title: title,
        eventTitle: _event,
        body: body,
        primaryLabel: action,
        secondaryLabel: 'Не смогу прийти',
        onSecondary: () {},
      ),
      width: 358,
    );
    expect(find.byType(DsButton), findsOneWidget);
    expect(find.text(action), findsNothing);
  });

  testWidgets('the title is a header', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _prompt(AttendanceStatus.confirmed));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Вы идёте на встречу')),
      isSemantics(isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('RTL: glyph at the start (right), buttons full width', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _prompt(AttendanceStatus.pending),
      width: 358,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    final glyph = tester.getRect(find.byType(DsIcon).first);
    final box = tester.getRect(prompt);
    expect(box.right - glyph.right, 24);
    expect(tester.getSize(find.byType(DsButton).first).width, 358 - 48);
  });

  test('Declined is not a status (BRQ-05 4.6)', () {
    expect(AttendanceStatus.values.map((status) => status.name), [
      'pending',
      'confirmed',
      'expired',
    ]);
  });

  testWidgets('320 × 2 and Kazakh copy do not overflow', (tester) async {
    await pumpProduct(
      tester,
      const AttendanceConfirmation(
        status: AttendanceStatus.pending,
        title: 'Кездесуге 60 минут қалды',
        eventTitle: 'Көк-Жайлауға бірге',
        body: 'Ұйымдастырушы кімді күтетінін білуі үшін қатысуды растаңыз.',
        deadline: '08:00-ге дейін жауап беріңіз',
        primaryLabel: 'Иә, барамын',
        secondaryLabel: 'Келе алмаймын',
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'attendance_confirmation',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing16,
      children: [
        for (final status in AttendanceStatus.values) _prompt(status),
      ],
    ),
    width: 358,
  );
}
