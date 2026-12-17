import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

BlockConfirmation _block(
  BlockStatus status, {
  bool blocking = false,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
  VoidCallback? onDone,
  VoidCallback? onReport,
}) => BlockConfirmation(
  status: status,
  title: status == BlockStatus.confirm
      ? 'Заблокировать пользователя?'
      : 'Пользователь заблокирован',
  name: 'Азамат С.',
  body: status == BlockStatus.confirm
      ? 'Пользователь не увидит ваши встречи и не сможет писать вам. '
            'Блокировку можно снять в настройках.'
      : 'Пользователь добавлен в список заблокированных. Управлять списком '
            'можно в настройках.',
  confirmLabel: 'Заблокировать',
  onConfirm: onConfirm ?? () {},
  blocking: blocking,
  cancelLabel: 'Отмена',
  onCancel: onCancel ?? () {},
  doneLabel: 'Готово',
  onDone: onDone ?? () {},
  reportLabel: 'Также пожаловаться',
  onReport: onReport,
);

void main() {
  usePackageAssets();

  testWidgets('confirm: avatar, header, destructive confirm and cancel', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final calls = <String>[];
    await pumpProduct(
      tester,
      _block(
        BlockStatus.confirm,
        onConfirm: () => calls.add('confirm'),
        onCancel: () => calls.add('cancel'),
      ),
      width: 358,
    );
    expect(
      tester.widget<DsAvatar>(find.byType(DsAvatar)).size,
      DsAvatarSize.large,
    );
    expect(
      tester.getSemantics(find.text('Заблокировать пользователя?')),
      isSemantics(isHeader: true),
    );
    final buttons = tester.widgetList<DsButton>(find.byType(DsButton)).toList();
    expect(buttons.map((button) => (button.type, button.tone)), [
      (DsButtonType.primary, DsActionTone.destructive),
      (DsButtonType.outlined, DsActionTone.normal),
    ]);
    expect(tester.getSize(find.byType(DsButton).first).width, 358);
    await tester.tap(find.text('Заблокировать'));
    await tester.tap(find.text('Отмена'));
    expect(calls, ['confirm', 'cancel']);
    handle.dispose();
  });

  testWidgets('blocking: confirm loading, cancel disabled', (tester) async {
    await pumpProduct(tester, _block(BlockStatus.confirm, blocking: true));
    final buttons = tester.widgetList<DsButton>(find.byType(DsButton)).toList();
    expect(buttons.first.loading, isTrue);
    expect(buttons.last.onPressed, isNull);
  });

  testWidgets('blocked: Done and the optional report', (tester) async {
    var reports = 0;
    await pumpProduct(tester, _block(BlockStatus.blocked));
    expect(find.byType(DsButton), findsOneWidget);
    expect(find.text('Заблокировать'), findsNothing);
    await pumpProduct(
      tester,
      _block(BlockStatus.blocked, onReport: () => reports++),
    );
    expect(
      tester
          .widgetList<DsButton>(find.byType(DsButton))
          .map((button) => button.type),
      [DsButtonType.primary, DsButtonType.text],
    );
    await tester.tap(find.text('Также пожаловаться'));
    expect(reports, 1);
  });

  testWidgets('the blocked title is a live region; confirm is not', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _block(BlockStatus.blocked));
    expect(
      tester.getSemantics(find.text('Пользователь заблокирован')),
      isSemantics(isHeader: true, isLiveRegion: true),
    );
    await pumpProduct(tester, _block(BlockStatus.confirm));
    expect(
      tester.getSemantics(find.text('Заблокировать пользователя?')),
      isNot(isSemantics(isLiveRegion: true)),
    );
    handle.dispose();
  });

  test('every status has a way out', () {
    expect(
      () => BlockConfirmation(
        status: BlockStatus.confirm,
        title: 't',
        name: 'n',
        body: 'b',
        confirmLabel: 'Заблокировать',
        onConfirm: () {},
      ),
      throwsAssertionError,
    );
    expect(
      () => BlockConfirmation(
        status: BlockStatus.blocked,
        title: 't',
        name: 'n',
        body: 'b',
        doneLabel: 'Готово',
      ),
      throwsAssertionError,
    );
  });

  testWidgets('unbounded 358; RTL; 320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(tester, _block(BlockStatus.confirm), width: null);
    expect(
      tester.getSize(find.byType(BlockConfirmation)).width,
      DsSize.productCardWidth,
    );
    await pumpProduct(
      tester,
      _block(BlockStatus.confirm),
      direction: TextDirection.rtl,
    );
    expect(
      tester.getTopRight(find.byType(DsAvatar)).dx,
      tester.getTopRight(find.byType(BlockConfirmation)).dx,
    );
    await pumpProduct(
      tester,
      BlockConfirmation(
        status: BlockStatus.confirm,
        title: 'Пайдаланушыны бұғаттау керек пе?',
        name: 'Азамат С.',
        body:
            'Пайдаланушы сіздің кездесулеріңізді көрмейді '
            'және сізге жаза алмайды.',
        confirmLabel: 'Бұғаттау',
        onConfirm: () {},
        cancelLabel: 'Бас тарту',
        onCancel: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'block_confirmation',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing32,
      children: [
        _block(BlockStatus.confirm),
        _block(BlockStatus.blocked, onReport: () {}),
      ],
    ),
    width: 358,
  );
}
