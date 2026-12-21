import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';

void main() {
  const box = Key('box');

  testWidgets('centres a page at 640 on a wide window', (tester) async {
    await pumpApp(
      tester,
      const DsContentWidth(
        child: SizedBox(key: box, width: double.infinity, height: 10),
      ),
      size: const Size(1024, 768),
      align: false,
    );
    final rect = tester.getRect(find.byKey(box));
    expect(rect.width, DsSize.pageMaxWidth);
    expect(rect.left, (1024 - DsSize.pageMaxWidth) / 2);
  });

  testWidgets('keeps a form at 480', (tester) async {
    await pumpApp(
      tester,
      const DsContentWidth.form(
        child: SizedBox(key: box, width: double.infinity, height: 10),
      ),
      size: const Size(768, 1024),
      align: false,
    );
    expect(tester.getSize(find.byKey(box)).width, DsSize.contentFormMaxWidth);
  });

  testWidgets('changes nothing on a phone', (tester) async {
    await pumpApp(
      tester,
      const DsContentWidth(
        child: SizedBox(key: box, width: double.infinity, height: 10),
      ),
      size: const Size(360, 800),
      align: false,
    );
    expect(tester.getRect(find.byKey(box)).left, 0);
    expect(tester.getSize(find.byKey(box)).width, 360);
  });
}
