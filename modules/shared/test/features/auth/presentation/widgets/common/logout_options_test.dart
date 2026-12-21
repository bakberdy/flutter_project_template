import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

LogoutOptions _options({
  VoidCallback? onHere,
  VoidCallback? onEverywhere,
  VoidCallback? onCancel,
  ButtonStatus thisDeviceButton = ButtonStatus.enabled,
  ButtonStatus allDevicesButton = ButtonStatus.enabled,
  ButtonStatus cancelButton = ButtonStatus.enabled,
}) => LogoutOptions(
  thisDeviceButton: thisDeviceButton,
  allDevicesButton: allDevicesButton,
  cancelButton: cancelButton,
  thisDeviceLabel: 'Только на этом устройстве',
  thisDeviceDescription: 'На других устройствах вход сохранится',
  onThisDevice: onHere ?? () {},
  allDevicesLabel: 'На всех устройствах',
  allDevicesDescription: 'Понадобится войти заново везде',
  onAllDevices: onEverywhere ?? () {},
  cancelLabel: 'Отмена',
  onCancel: onCancel ?? () {},
);

void main() {
  usePackageAssets();

  testWidgets('two options, the second destructive, then Cancel', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpProduct(
      tester,
      _options(
        onHere: () => calls.add('here'),
        onEverywhere: () => calls.add('everywhere'),
        onCancel: () => calls.add('cancel'),
      ),
    );
    final rows = tester
        .widgetList<DsSettingsRow>(find.byType(DsSettingsRow))
        .toList();
    expect(rows.map((row) => row.leadingIcon), [
      DsIcons.person,
      DsIcons.close,
    ]);
    expect(rows.map((row) => row.tone), [
      DsActionTone.normal,
      DsActionTone.destructive,
    ]);
    expect(
      rows.map((row) => row.accessory),
      everyElement(DsSettingsAccessory.none),
    );
    final cancel = tester.widget<DsButton>(find.byType(DsButton));
    expect(cancel.type, DsButtonType.secondary);
    expect(tester.getSize(find.byType(DsButton)).width, 408);
    await tester.tap(find.text('Только на этом устройстве'));
    await tester.tap(find.text('На всех устройствах'));
    await tester.tap(find.text('Отмена'));
    expect(calls, ['here', 'everywhere', 'cancel']);
    expect(
      tester.getTopLeft(find.byType(DsButton)).dy -
          tester.getBottomLeft(find.byType(DsSettingsRow).last).dy,
      16,
    );
  });

  testWidgets('signing out: the tapped option loads, the rest is off', (
    tester,
  ) async {
    for (final here in [true, false]) {
      final scope = here ? 'this device' : 'all devices';
      final calls = <String>[];
      await pumpProduct(
        tester,
        _options(
          thisDeviceButton: here ? ButtonStatus.loading : ButtonStatus.disabled,
          allDevicesButton: here ? ButtonStatus.disabled : ButtonStatus.loading,
          cancelButton: ButtonStatus.disabled,
          onHere: () => calls.add('here'),
          onEverywhere: () => calls.add('everywhere'),
          onCancel: () => calls.add('cancel'),
        ),
      );
      final rows = tester
          .widgetList<DsSettingsRow>(find.byType(DsSettingsRow))
          .toList();
      expect(rows.map((row) => row.loading), [here, !here], reason: scope);
      expect(rows.map((row) => row.enabled), [here, !here], reason: scope);
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).onPressed,
        isNull,
      );
      await tester.tap(find.text('Только на этом устройстве'));
      await tester.tap(find.text('На всех устройствах'));
      await tester.tap(find.text('Отмена'));
      expect(calls, isEmpty, reason: scope);
    }
  });

  testWidgets('unbounded 408; 320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(tester, _options(), width: null);
    expect(
      tester.getSize(find.byType(LogoutOptions)).width,
      DsSize.productListWidth,
    );
    await pumpProduct(
      tester,
      LogoutOptions(
        thisDeviceLabel: 'Тек осы құрылғыда',
        thisDeviceDescription: 'Басқа құрылғыларда кіру сақталады',
        onThisDevice: () {},
        allDevicesLabel: 'Барлық құрылғыларда',
        allDevicesDescription: 'Барлық жерде қайта кіру керек болады',
        onAllDevices: () {},
        cancelLabel: 'Бас тарту',
        onCancel: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens('logout_options', _options);
}
