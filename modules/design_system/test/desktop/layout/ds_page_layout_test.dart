import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/desktop/layout/internal/ds_skip_link.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

const _body = Key('body');
const _rail = Key('rail');
const _sidebar = Key('sidebar');
const _header = Key('header');

Widget _layout({
  DsPageContainer container = DsPageContainer.reading,
  bool navigation = true,
  bool header = true,
  bool scrollable = true,
  double bodyHeight = 400,
  Widget? body,
}) => DsPageLayout(
  container: container,
  scrollable: scrollable,
  navigation: navigation ? const SizedBox(key: _sidebar, width: 240) : null,
  compactNavigation: navigation ? const SizedBox(key: _rail, width: 80) : null,
  header: header ? const SizedBox(key: _header, height: 64) : null,
  body: body ?? SizedBox(key: _body, height: scrollable ? bodyHeight : null),
);

Future<void> _pump(WidgetTester tester, Widget child, {double width = 1440}) =>
    pumpDesktop(tester, child, size: Size(width, 900), align: false);

Rect _bodyRect(WidgetTester tester) => tester.getRect(find.byKey(_body));

void main() {
  usePackageAssets();

  testWidgets('containers: 720 / 1200 / fluid, centred, margin 32', (
    tester,
  ) async {
    // 1440 − 240 sidebar − 2 × 32 margin.
    const area = 1440 - 240 - 64.0;
    const expected = {
      DsPageContainer.reading: 720.0,
      DsPageContainer.standard: 1136.0,
      DsPageContainer.wide: area,
    };
    for (final MapEntry(key: container, value: width) in expected.entries) {
      await _pump(tester, _layout(container: container));
      final body = _bodyRect(tester);
      expect(body.width, width, reason: '$container');
      expect(body.left, 240 + 32 + (area - width) / 2, reason: '$container');
      expect(body.top, 64 + 32, reason: '$container');
    }
    await _pump(
      tester,
      _layout(container: DsPageContainer.standard),
      width: 1920,
    );
    expect(_bodyRect(tester).width, 1200);
  });

  testWidgets('breakpoints: navigation at 1200, margins 32 / 24 / 16', (
    tester,
  ) async {
    await _pump(tester, _layout());
    expect(find.byKey(_sidebar), findsOneWidget);
    expect(find.byKey(_rail), findsNothing);

    await _pump(tester, _layout(), width: 1000);
    expect(find.byKey(_sidebar), findsNothing);
    expect(find.byKey(_rail), findsOneWidget);
    expect(_bodyRect(tester).top, 64 + 24);
    expect(_bodyRect(tester).width, 720);

    await _pump(tester, _layout(navigation: false), width: 480);
    expect(_bodyRect(tester).topLeft, const Offset(16, 64 + 16));
    expect(_bodyRect(tester).width, 480 - 32);

    // Without a compact navigation the navigation stays below 1200.
    await _pump(
      tester,
      const DsPageLayout(
        navigation: SizedBox(key: _sidebar, width: 240),
        body: SizedBox(key: _body, height: 10),
      ),
      width: 1000,
    );
    expect(find.byKey(_sidebar), findsOneWidget);
  });

  testWidgets('missing slots take no space', (tester) async {
    await _pump(
      tester,
      _layout(
        navigation: false,
        header: false,
        container: DsPageContainer.wide,
      ),
    );
    expect(_bodyRect(tester).topLeft, const Offset(32, 32));
    expect(_bodyRect(tester).width, 1440 - 64);
  });

  testWidgets('body scrolls under a fixed header and navigation', (
    tester,
  ) async {
    await _pump(tester, _layout(bodyHeight: 2000));
    final headerTop = tester.getTopLeft(find.byKey(_header)).dy;
    await tester.dragFrom(const Offset(800, 500), const Offset(0, -500));
    await tester.pump();
    expect(tester.getTopLeft(find.byKey(_header)).dy, headerTop);
    expect(tester.getTopLeft(find.byKey(_sidebar)).dy, 0);
    expect(_bodyRect(tester).top, lessThan(64 + 32 - 400));
  });

  testWidgets('scrollable false gives the body the bounded area', (
    tester,
  ) async {
    await _pump(tester, _layout(scrollable: false));
    expect(_bodyRect(tester).height, 900 - 64 - 64);
    expect(find.byType(SingleChildScrollView), findsNothing);
  });

  testWidgets('landmarks: navigation and main', (tester) async {
    await _pump(tester, _layout());
    Finder role(SemanticsRole value) => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.role == value,
    );
    expect(
      find.ancestor(
        of: find.byKey(_sidebar),
        matching: role(SemanticsRole.navigation),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(of: find.byKey(_body), matching: role(SemanticsRole.main)),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byKey(_header),
        matching: role(SemanticsRole.main),
      ),
      findsNothing,
    );
  });

  testWidgets('skip link first, shown only while focused; moves to body', (
    tester,
  ) async {
    final pressed = <String>[];
    Widget button(String label) => DsButton(
      label: label,
      expand: false,
      onPressed: () => pressed.add(label),
    );
    await _pump(
      tester,
      DsPageLayout(
        navigation: button('Nav'),
        header: button('Header'),
        body: Column(children: [button('Body 1'), button('Body 2')]),
      ),
    );
    Opacity opacity() => tester.widget<Opacity>(
      find.descendant(
        of: find.byType(DsSkipLink),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacity().opacity, 0);
    expect(opacity().alwaysIncludeSemantics, isTrue);

    await pressKey(tester, LogicalKeyboardKey.tab);
    expect(opacity().opacity, 1);
    expect(find.text('Skip to main content'), findsOneWidget);

    // Navigation → header → body.
    final order = <String>[];
    for (var i = 0; i < 4; i++) {
      await pressKey(tester, LogicalKeyboardKey.tab);
      await pressKey(tester, LogicalKeyboardKey.enter);
      order.add(pressed.removeLast());
    }
    expect(order, ['Nav', 'Header', 'Body 1', 'Body 2']);

    // Back to the skip link and through it.
    await pressKey(tester, LogicalKeyboardKey.tab);
    expect(opacity().opacity, 1);
    await pressKey(tester, LogicalKeyboardKey.enter);
    expect(opacity().opacity, 0);
    await pressKey(tester, LogicalKeyboardKey.enter);
    expect(pressed, ['Body 1']);
  });

  testWidgets('skip link is the first node for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      DsPageLayout(
        navigation: DsButton(label: 'Nav', onPressed: () {}),
        body: DsButton(label: 'Body', onPressed: () {}),
      ),
    );
    final labels = semanticsLabels(tester);
    expect(labels, ['Skip to main content', 'Nav', 'Body']);
    handle.dispose();
  });

  testWidgets('skip link scrolls the first body control into view', (
    tester,
  ) async {
    final pressed = <String>[];
    await _pump(
      tester,
      DsPageLayout(
        header: const SizedBox(key: _header, height: 64),
        body: Column(
          children: [
            DsButton(
              label: 'First',
              expand: false,
              onPressed: () => pressed.add('First'),
            ),
            const SizedBox(height: 2000),
            DsButton(
              label: 'Last',
              expand: false,
              onPressed: () => pressed.add('Last'),
            ),
          ],
        ),
      ),
    );
    await tester.dragFrom(const Offset(700, 500), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('First')).dy, lessThan(0));
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('First')).dy, greaterThanOrEqualTo(64));
    await pressKey(tester, LogicalKeyboardKey.enter);
    expect(pressed, ['First']);
  });

  testWidgets('RTL: navigation on the right, margins, skip link top right', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      _layout(container: DsPageContainer.wide),
      direction: TextDirection.rtl,
      align: false,
    );
    expect(tester.getTopRight(find.byKey(_sidebar)).dx, 1440);
    expect(_bodyRect(tester).right, 1440 - 240 - 32);
    expect(_bodyRect(tester).left, 32);
    await pressKey(tester, LogicalKeyboardKey.tab);
    final link = tester.getRect(find.byType(DsSkipLink));
    expect(link.right, 1440 - 8);
    expect(link.top, 8);
  });

  testWidgets('skip link with no focusable body focuses the main area', (
    tester,
  ) async {
    await _pump(tester, _layout());
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.enter);
    final focused = FocusManager.instance.primaryFocus;
    expect(focused?.debugLabel, 'DsPageLayout main');
  });

  testWidgets('320 wide, text scale 2: no overflow', (tester) async {
    await pumpDesktop(
      tester,
      _layout(),
      size: const Size(320, 640),
      textScale: 2,
      align: false,
    );
    expect(tester.takeException(), isNull);
  });
}
