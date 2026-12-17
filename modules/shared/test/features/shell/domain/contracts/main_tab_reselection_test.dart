import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A tall list that scrolls to the top on a reselection.
class _TabRoot extends StatefulWidget {
  const _TabRoot();

  @override
  State<_TabRoot> createState() => _TabRootState();
}

class _TabRootState extends State<_TabRoot> {
  final ScrollController controller = ScrollController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MainTabScrollToTop(
    controller: controller,
    child: ListView(
      controller: controller,
      children: [
        for (var i = 0; i < 50; i++) SizedBox(height: 100, child: Text('$i')),
      ],
    ),
  );
}

void main() {
  late MainTabReselection reselection;
  final navigatorKey = GlobalKey<NavigatorState>();

  setUp(() => reselection = MainTabReselection());
  tearDown(() => reselection.dispose());

  Future<void> pumpRoot(
    WidgetTester tester, {
    bool tickerEnabled = true,
    bool withScope = true,
  }) async {
    final Widget root = TickerMode(
      enabled: tickerEnabled,
      child: const _TabRoot(),
    );
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: Scaffold(
          body: withScope
              ? MainTabReselectionScope(reselection: reselection, child: root)
              : root,
        ),
      ),
    );
  }

  double offset(WidgetTester tester) => tester
      .state<_TabRootState>(find.byType(_TabRoot, skipOffstage: false))
      .controller
      .offset;

  Future<void> scrollDown(WidgetTester tester) async {
    tester
        .state<_TabRootState>(find.byType(_TabRoot, skipOffstage: false))
        .controller
        .jumpTo(1200);
    await tester.pump();
  }

  testWidgets('scrolls the active tab root to its top', (tester) async {
    await pumpRoot(tester);
    await scrollDown(tester);

    reselection.reselect();
    await tester.pumpAndSettle();

    expect(offset(tester), 0);
  });

  testWidgets('keeps an inactive tab where it is', (tester) async {
    await pumpRoot(tester, tickerEnabled: false);
    await scrollDown(tester);

    reselection.reselect();
    await tester.pumpAndSettle();

    expect(offset(tester), 1200);
  });

  testWidgets('keeps the tab root under a pushed route', (tester) async {
    await pumpRoot(tester);
    await scrollDown(tester);
    navigatorKey.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
    );
    await tester.pumpAndSettle();

    reselection.reselect();
    await tester.pumpAndSettle();

    expect(offset(tester), 1200);
  });

  testWidgets('does nothing without a shell', (tester) async {
    await pumpRoot(tester, withScope: false);
    await scrollDown(tester);

    reselection.reselect();
    await tester.pumpAndSettle();

    expect(offset(tester), 1200);
  });

  testWidgets('does nothing without attached scroll views', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MainTabReselectionScope(
        reselection: reselection,
        child: MainTabScrollToTop(
          controller: controller,
          child: const SizedBox.shrink(),
        ),
      ),
    );

    reselection.reselect();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
