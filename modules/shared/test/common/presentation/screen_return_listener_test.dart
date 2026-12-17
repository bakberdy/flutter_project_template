import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('ScreenReturnListener (BRQ-10 S1, AC9)', () {
    Future<NavigatorState> pumpScreen(
      WidgetTester tester,
      List<int> returns,
    ) async {
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: ScreenReturnListener(
            onReturn: (_) => returns.add(returns.length),
            child: const SizedBox(),
          ),
        ),
      );
      return tester.state<NavigatorState>(find.byType(Navigator));
    }

    testWidgets('does not report its first appearance', (tester) async {
      final returns = <int>[];
      await pumpScreen(tester, returns);
      await tester.pumpAndSettle();
      expect(returns, isEmpty);
    });

    testWidgets('reports once each time a page over it is left', (
      tester,
    ) async {
      final returns = <int>[];
      final navigator = await pumpScreen(tester, returns);

      for (var i = 1; i <= 2; i++) {
        navigator.push(
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const SizedBox(),
          ),
        );
        await tester.pumpAndSettle();
        expect(returns.length, i - 1, reason: 'still covered');
        navigator.pop();
        await tester.pumpAndSettle();
        expect(returns.length, i);
      }
    });

    testWidgets('a see-through page over it is not a departure', (
      tester,
    ) async {
      final returns = <int>[];
      final navigator = await pumpScreen(tester, returns);

      navigator.push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, _, _) => const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();

      expect(returns, isEmpty);
    });
  });
}
