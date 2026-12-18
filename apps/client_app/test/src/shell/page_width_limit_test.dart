import 'package:client_app/src/shell/page_width_limit.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a wide screen keeps the page at its maximum width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: PageWidthLimit(child: SizedBox.expand(key: Key('page'))),
      ),
    );

    expect(
      tester.getSize(find.byKey(const Key('page'))).width,
      DsSize.pageMaxWidth,
    );
  });

  testWidgets('a narrow screen is not changed', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: PageWidthLimit(child: SizedBox.expand(key: Key('page'))),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('page'))).width, 400);
  });
}
