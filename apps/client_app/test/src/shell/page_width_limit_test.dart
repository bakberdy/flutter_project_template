import 'package:client_app/src/shell/page_width_limit.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _page = Key('page');

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size, padding: padding, viewPadding: padding),
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: PageWidthLimit(child: SizedBox.expand(key: _page)),
      ),
    ),
  );
}

void main() {
  testWidgets('a wide screen keeps the page beside the rail at its maximum '
      'width', (tester) async {
    await _pump(tester, const Size(1200, 800));
    expect(
      tester.getSize(find.byKey(_page)).width,
      DsSize.pageMaxWidth + DsSize.navigationRailWidth,
    );
  });

  testWidgets('a narrow screen is not changed', (tester) async {
    await _pump(tester, const Size(400, 800));
    expect(tester.getSize(find.byKey(_page)).width, 400);
  });

  testWidgets('a centred page no longer pads for a notch it is clear of', (
    tester,
  ) async {
    await _pump(
      tester,
      const Size(932, 430),
      padding: const EdgeInsets.symmetric(horizontal: 59),
    );
    final context = tester.element(find.byKey(_page));
    // 932 - 736 leaves 98 on each side, more than the 59 notch.
    expect(MediaQuery.paddingOf(context).left, 0);
    expect(MediaQuery.paddingOf(context).right, 0);
  });

  testWidgets('a narrow margin keeps the rest of the notch', (tester) async {
    await _pump(
      tester,
      const Size(780, 360),
      padding: const EdgeInsets.only(left: 44),
    );
    final context = tester.element(find.byKey(_page));
    // 780 - 736 leaves 22 on each side.
    expect(MediaQuery.paddingOf(context).left, 22);
  });
}
