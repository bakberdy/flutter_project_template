import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _meet = 'Сбор: парковка у Медеу';
const _visit = 'Активность: Көк-Жайлау';

PlaceRoute _route({
  String? meetLabel = _meet,
  String? visitLabel = _visit,
  VoidCallback? onRoute,
}) => PlaceRoute(
  meetLabel: meetLabel,
  visitLabel: visitLabel,
  routeLabel: 'Маршрут',
  onRoute: onRoute,
);

void main() {
  usePackageAssets();

  testWidgets('the two places differ in glyph and label (BRQ-14 AC7)', (
    tester,
  ) async {
    await pumpProduct(tester, _route());
    for (final (label, icon) in [
      (_meet, DsIcons.person),
      (_visit, DsIcons.mapPin),
    ]) {
      final row = find.ancestor(
        of: find.text(label),
        matching: find.byType(Row),
      );
      final glyph = tester.widget<DsIcon>(
        find.descendant(of: row.first, matching: find.byType(DsIcon)),
      );
      expect(glyph.icon, icon, reason: label);
    }
  });

  testWidgets('an empty label counts as none', (tester) async {
    await pumpProduct(tester, _route(meetLabel: ''));
    expect(find.text(_visit), findsOneWidget);
    expect(find.byType(DsIcon), findsOneWidget);
  });

  testWidgets('without labels only the Route button shows', (tester) async {
    await pumpProduct(
      tester,
      _route(meetLabel: null, visitLabel: null, onRoute: () {}),
    );
    expect(find.byType(DsButton), findsOneWidget);
    expect(
      tester.getSize(find.byType(PlaceRoute)).height,
      tester.getSize(find.byType(DsButton)).height,
    );
  });

  testWidgets('Route hands off through the callback; hidden without it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var routes = 0;
    await pumpProduct(tester, _route(onRoute: () => routes++));
    final button = tester.widget<DsButton>(find.byType(DsButton));
    expect(button.type, DsButtonType.outlined);
    expect(button.trailingIcon, DsIcons.openInNew);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Маршрут')),
      isSemantics(isButton: true, hint: 'Откроет приложение карт'),
    );
    await tester.tap(find.text('Маршрут'));
    expect(routes, 1);
    await pumpProduct(tester, _route());
    expect(find.byType(DsButton), findsNothing);
    handle.dispose();
  });

  testWidgets('unbounded width 560; 320 × 2 does not overflow', (tester) async {
    await pumpProduct(tester, _route(), width: null);
    expect(tester.getSize(find.byType(PlaceRoute)).width, 560);
    await pumpProduct(
      tester,
      _route(onRoute: () {}),
      width: 320,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'place_route',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        _route(onRoute: () {}),
        _route(meetLabel: null),
      ],
    ),
  );
}
