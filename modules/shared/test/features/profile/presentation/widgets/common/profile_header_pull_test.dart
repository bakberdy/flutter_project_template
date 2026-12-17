import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

Future<void> _pump(
  WidgetTester tester, {
  bool refreshing = false,
  double topInset = 0,
}) async {
  tester.view.physicalSize = const Size(390, 800);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: topInset);
  tester.view.viewPadding = FakeViewPadding(top: topInset);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: SharedLocalizations.supportedLocales,
      home: Scaffold(
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: ProfileHeader(
                view: ProfileView.own,
                name: 'Айдана К.',
                refreshing: refreshing,
                onAvatarTap: () {},
                onSettings: () {},
                coverActionLabel: 'Добавить обложку',
                onCoverTap: () {},
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 1200)),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the cover stays while the page is pulled down', (tester) async {
    await _pump(tester);
    final cover = find.byType(DsCoverArt);
    final name = find.text('Айдана К.');
    final coverTop = tester.getTopLeft(cover).dy;
    final nameTop = tester.getTopLeft(name).dy;

    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(0, 120));
    await tester.pump();

    expect(tester.getTopLeft(cover).dy, coverTop);
    expect(tester.getTopLeft(name).dy, greaterThan(nameTop));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('refreshing moves the name down by the refresh gap', (
    tester,
  ) async {
    await _pump(tester);
    final before = tester.getTopLeft(find.text('Айдана К.')).dy;

    await _pump(tester, refreshing: true);
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Айдана К.')).dy - before,
      ProfileHeader.refreshGap,
    );
  });

  testWidgets('the cover actions sit below the status bar inset', (
    tester,
  ) async {
    await _pump(tester, topInset: 59);

    final top = tester.getTopLeft(find.byType(DsIconButton)).dy;
    expect(top, greaterThanOrEqualTo(59));
    expect(
      tester.getTopLeft(find.widgetWithText(DsButton, 'Добавить обложку')).dy,
      greaterThanOrEqualTo(59),
    );
  });

  testWidgets('the camera badge is not clipped by the avatar button', (
    tester,
  ) async {
    await _pump(tester);

    expect(
      find.descendant(
        of: find.byType(DsPressable),
        matching: find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == '_CameraBadge',
        ),
      ),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == '_CameraBadge',
      ),
      findsOneWidget,
    );
  });

  test('the cover extent follows the cover aspect', () {
    expect(
      ProfileHeader.coverExtent(390),
      closeTo(390 / DsSize.profileCoverAspect, 0.01),
    );
  });
}
