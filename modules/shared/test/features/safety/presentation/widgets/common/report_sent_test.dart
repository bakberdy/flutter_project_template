import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

ReportSent _sent({VoidCallback? onDone, String? details}) => ReportSent(
  title: 'Жалоба отправлена',
  body:
      'Обращение поступило на рассмотрение. Спасибо, что помогаете делать '
      'сообщество лучше.',
  details: details ?? 'Номер обращения KZ-2026-000123 · ответ до 21 марта',
  doneLabel: 'Готово',
  onDone: onDone ?? () {},
);

void main() {
  usePackageAssets();

  testWidgets('success glyph, header, case details and Done', (tester) async {
    final handle = tester.ensureSemantics();
    var done = 0;
    await pumpProduct(tester, _sent(onDone: () => done++), width: 560);
    final glyph = tester.widget<DsIcon>(find.byType(DsIcon));
    expect(
      (glyph.icon, glyph.size),
      (DsIcons.statusSuccess, DsSize.reportSentIcon),
    );
    expect(
      tester.getSemantics(find.text('Жалоба отправлена')),
      isSemantics(isHeader: true, isLiveRegion: true),
    );
    expect(
      find.text('Номер обращения KZ-2026-000123 · ответ до 21 марта'),
      findsOneWidget,
    );
    await tester.tap(find.text('Готово'));
    expect(done, 1);
    handle.dispose();
  });

  testWidgets('no details; unbounded 560; 320 × 2 fits', (tester) async {
    await pumpProduct(tester, _sent(details: ''), width: null);
    expect(find.textContaining('KZ-2026'), findsNothing);
    expect(
      tester.getSize(find.byType(ReportSent)).width,
      DsSize.productPanelWidth,
    );
    await pumpProduct(tester, _sent(), width: 320, textScale: 2);
    expect(tester.takeException(), isNull);
  });

  productGoldens('report_sent', _sent, width: 560);
}
