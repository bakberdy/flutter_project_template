import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/package_assets.dart';
import 'overlay_harness.dart';

const _title = 'Удалить встречу?';
const _text = 'Участники получат уведомление об отмене.';

DsOverlayAction<bool> _confirm({bool destructive = false}) =>
    DsOverlayAction(label: 'Удалить', value: true, destructive: destructive);
const _cancel = DsOverlayAction<bool>(label: 'Отмена', value: false);

void main() {
  usePackageAssets();

  group('DsAlert', () {
    for (final (width, sheet) in [(390.0, true), (1280.0, false)]) {
      testWidgets('at $width opens a ${sheet ? 'sheet' : 'dialog'} alert '
          'and returns the value', (tester) async {
        bool? result;
        await pumpOverlayHost(tester, (context) async {
          result = await DsAlert.show<bool>(
            context,
            title: _title,
            description: _text,
            primaryAction: _confirm(),
            secondaryAction: _cancel,
          );
        }, width: width);
        await openOverlay(tester);
        expect(
          find.byType(DsBottomSheet<bool>),
          sheet ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(DsDialog<bool>),
          sheet ? findsNothing : findsOneWidget,
        );
        await tester.tap(find.text('Удалить'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      });
    }
  });
}
