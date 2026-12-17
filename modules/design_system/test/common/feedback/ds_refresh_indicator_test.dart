import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Future<void> Function() onRefresh,
  double edgeOffset = 0,
}) => tester.pumpWidget(
  MaterialApp(
    theme: DsTheme.light(),
    home: Scaffold(
      body: DsRefreshIndicator(
        onRefresh: onRefresh,
        edgeOffset: edgeOffset,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [SizedBox(height: 200)],
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a pull down reloads the content', (tester) async {
    var refreshed = 0;
    await _pump(tester, onRefresh: () async => refreshed++);

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(refreshed, 1);
  });

  testWidgets('the spinner opens below the edge offset', (tester) async {
    await _pump(tester, onRefresh: () async {}, edgeOffset: 200);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, 200));
    await tester.pump();

    final spinner = find.byType(RefreshProgressIndicator);
    expect(spinner, findsOneWidget);
    expect(tester.getTopLeft(spinner).dy, greaterThanOrEqualTo(200));
    await gesture.up();
    await tester.pumpAndSettle();
  });
}
