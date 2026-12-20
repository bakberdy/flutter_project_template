import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

/// The exact retry time, not Figma's "a minute".
OtpLimitDialog _dialog({
  OtpLimitLayout layout = OtpLimitLayout.panel,
  bool ready = false,
  VoidCallback? onRetry,
  VoidCallback? onBack,
}) => layout == OtpLimitLayout.content
    ? OtpLimitDialog(
        layout: layout,
        message:
            'Новый код можно запросить через час. '
            'Уже отправленный код больше не действует.',
        timer: ready ? 'Можно повторить' : 'Повторить через 59:12',
        retryButton: ButtonStatus.fromEnabled(enabled: ready),
      )
    : OtpLimitDialog(
        layout: layout,
        title: 'Слишком много попыток',
        message:
            'Новый код можно запросить через час. '
            'Уже отправленный код больше не действует.',
        timer: ready ? 'Можно повторить' : 'Повторить через 59:12',
        retryButton: ButtonStatus.fromEnabled(enabled: ready),
        retryLabel: 'Повторить',
        onRetry: onRetry ?? () {},
        backLabel: 'Назад к вводу номера',
        onBack: onBack ?? () {},
      );

void main() {
  usePackageAssets();
  final theme = DsTheme.light();
  final scheme = theme.colorScheme;

  testWidgets('panel waiting: badge, title, centred texts, Retry disabled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _dialog(), width: 392);
    final badge = find.byType(DecoratedBox).first;
    expect(tester.getSize(badge), const Size.square(64));
    expect(
      (tester.widget<DecoratedBox>(badge).decoration as ShapeDecoration).color,
      scheme.error.withValues(alpha: DsState.badgeTint),
    );
    final glyph = tester.widget<DsIcon>(find.byType(DsIcon));
    expect(
      (glyph.icon, glyph.size, glyph.color),
      (DsIcons.error, DsSize.overlayStatusIcon, scheme.error),
    );
    expect(
      tester.getSemantics(find.text('Слишком много попыток')),
      isSemantics(isHeader: true),
    );
    expect(
      tester.widget<Text>(find.text('Повторить через 59:12')).textAlign,
      TextAlign.center,
    );
    final buttons = tester.widgetList<DsButton>(find.byType(DsButton)).toList();
    expect(buttons.map((button) => button.type), [
      DsButtonType.primary,
      DsButtonType.text,
    ]);
    expect(buttons.first.onPressed, isNull);
    expect(tester.getSize(find.byType(DsButton).first).width, 392);
    handle.dispose();
  });

  testWidgets('panel ready: Retry enabled; Back always', (tester) async {
    final calls = <String>[];
    await pumpProduct(
      tester,
      _dialog(
        ready: true,
        onRetry: () => calls.add('retry'),
        onBack: () => calls.add('back'),
      ),
    );
    await tester.tap(find.text('Повторить'));
    await tester.tap(find.text('Назад к вводу номера'));
    expect(calls, ['retry', 'back']);
  });

  testWidgets('content: no title, no buttons; unbounded 392', (tester) async {
    await pumpProduct(
      tester,
      _dialog(layout: OtpLimitLayout.content),
      width: null,
    );
    expect(find.text('Слишком много попыток'), findsNothing);
    expect(find.byType(DsButton), findsNothing);
    expect(
      tester.getSize(find.byType(OtpLimitDialog)).width,
      DsSize.productSheetWidth,
    );
  });

  testWidgets('announces once when retry becomes ready; timer not live', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _dialog());
    expect(
      tester.getSemantics(find.text('Повторить через 59:12')),
      isNot(isSemantics(isLiveRegion: true)),
    );
    tester.takeAnnouncements();
    await pumpProduct(tester, _dialog(ready: true));
    expect(tester.takeAnnouncements(), [
      isAccessibilityAnnouncement('Можно повторить'),
    ]);
    await pumpProduct(tester, _dialog(ready: true));
    expect(tester.takeAnnouncements(), isEmpty);
    handle.dispose();
  });

  test('the content layout takes no title or actions', () {
    expect(
      () => OtpLimitDialog(
        layout: OtpLimitLayout.content,
        title: 'Слишком много попыток',
        message: 'm',
        timer: 't',
      ),
      throwsAssertionError,
    );
  });

  testWidgets('320 × 2 Kazakh wraps without overflow', (tester) async {
    await pumpProduct(
      tester,
      OtpLimitDialog(
        title: 'Әрекеттер тым көп',
        message:
            'Жаңа кодты бір сағаттан кейін сұрауға болады. '
            'Жіберілген код енді жарамайды.',
        timer: '59:12 кейін қайталау',
        retryLabel: 'Қайталау',
        onRetry: () {},
        backLabel: 'Нөмірді енгізуге оралу',
        onBack: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'otp_limit_dialog',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing32,
      children: [
        _dialog(),
        _dialog(layout: OtpLimitLayout.content, ready: true),
      ],
    ),
    width: 392,
  );
}
