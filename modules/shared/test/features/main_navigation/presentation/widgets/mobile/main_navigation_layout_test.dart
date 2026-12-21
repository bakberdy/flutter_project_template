import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

/// A body that counts its states, to show it survives a rotation.
class _Body extends StatefulWidget {
  const _Body();

  static int created = 0;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  @override
  void initState() {
    super.initState();
    _Body.created++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand(
    child: Text('Body'),
  );
}

void main() {
  usePackageAssets();

  Widget layout({
    bool visible = true,
    ValueChanged<int>? onSelected,
  }) => MainNavigationLayout(
    destinations: mainDestinations(),
    selectedIndex: 1,
    onSelected: onSelected ?? (_) {},
    navigationVisible: visible,
    body: const _Body(),
  );

  Future<void> pumpLayout(
    WidgetTester tester,
    Size size, {
    bool visible = true,
    ValueChanged<int>? onSelected,
    EdgeInsets padding = EdgeInsets.zero,
    double textScale = 1,
  }) => pumpShell(
    tester,
    size: size,
    padding: padding,
    textScale: textScale,
    child: layout(visible: visible, onSelected: onSelected),
  );

  testWidgets('on a wide tablet the rail sits at the window edge and the page '
      'stays at its maximum width, centred beside it', (tester) async {
    await pumpLayout(tester, const Size(1366, 1024));
    final rail = tester.getRect(find.byType(DsNavigationRail));
    expect(rail.left, 0);
    final body = tester.getRect(find.text('Body'));
    expect(body.width, DsSize.pageMaxWidth);
    const room = 1366 - DsSize.navigationRailWidth;
    expect(
      body.left,
      DsSize.navigationRailWidth + (room - DsSize.pageMaxWidth) / 2,
    );
  });

  testWidgets('beside the rail a page narrower than the maximum fills the '
      'space', (tester) async {
    await pumpLayout(tester, const Size(700, 1000));
    final body = tester.getRect(find.text('Body'));
    expect(body.width, 700 - DsSize.navigationRailWidth);
  });

  testWidgets('a phone in portrait gets the bottom bar', (tester) async {
    await pumpLayout(tester, const Size(360, 800));
    expect(find.byType(BottomNavigation), findsOneWidget);
    expect(find.byType(DsNavigationRail), findsNothing);
  });

  for (final size in const [
    Size(800, 360),
    Size(768, 1024),
    Size(1024, 768),
    Size(1366, 1024),
  ]) {
    testWidgets('a ${size.width.toInt()} × ${size.height.toInt()} window '
        'gets the rail at the start edge', (tester) async {
      await pumpLayout(tester, size);
      expect(find.byType(DsNavigationRail), findsOneWidget);
      expect(find.byType(BottomNavigation), findsNothing);
      expect(tester.getTopLeft(find.byType(DsNavigationRail)).dx, 0);
      final room = size.width - DsSize.navigationRailWidth;
      expect(
        tester.getTopLeft(find.text('Body')).dx,
        DsSize.navigationRailWidth +
            (room > DsSize.pageMaxWidth ? (room - DsSize.pageMaxWidth) / 2 : 0),
      );
    });
  }

  testWidgets('the body keeps its state across a rotation', (tester) async {
    _Body.created = 0;
    await pumpLayout(tester, const Size(360, 800));
    await pumpLayout(tester, const Size(800, 360));
    await pumpLayout(tester, const Size(360, 800));
    expect(_Body.created, 1);
  });

  testWidgets('a rail tap selects, also the selected destination', (
    tester,
  ) async {
    final taps = <int>[];
    await pumpLayout(tester, const Size(1024, 768), onSelected: taps.add);
    await tester.tap(find.text('Profile'));
    await tester.tap(find.text('Notifications'));
    expect(taps, [2, 1]);
  });

  testWidgets('hidden navigation shows neither bar nor rail', (tester) async {
    await pumpLayout(tester, const Size(360, 800), visible: false);
    expect(find.byType(BottomNavigation), findsNothing);
    await pumpLayout(tester, const Size(1024, 768), visible: false);
    expect(find.byType(DsNavigationRail), findsNothing);
  });

  testWidgets('beside the rail the body loses the start notch padding', (
    tester,
  ) async {
    await pumpLayout(
      tester,
      const Size(800, 360),
      padding: const EdgeInsets.only(left: 44),
    );
    final context = tester.element(find.text('Body'));
    expect(MediaQuery.paddingOf(context).left, 0);
    expect(
      tester.getSize(find.byType(DsNavigationRail)).width,
      DsSize.navigationRailWidth + 44,
    );
  });

  for (final size in const [
    Size(360, 800),
    Size(800, 360),
    Size(768, 1024),
    Size(1024, 768),
    Size(1366, 1024),
  ]) {
    testWidgets('lays out at ${size.width.toInt()} × ${size.height.toInt()} '
        'with 200 % text', (tester) async {
      await pumpLayout(tester, size, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('meets the guidelines with the rail', (tester) async {
    await pumpLayout(tester, const Size(1024, 768));
    await expectAccessibilityGuidelines(tester);
  });
}
