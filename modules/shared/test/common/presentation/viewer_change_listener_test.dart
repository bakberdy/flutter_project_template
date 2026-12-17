import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  Widget host({
    required String? userId,
    required List<String?> changes,
    Key? key,
  }) => Directionality(
    textDirection: TextDirection.ltr,
    child: CurrentViewerScope(
      userId: userId,
      child: ViewerChangeListener(
        key: key,
        onChanged: (context) =>
            changes.add(CurrentViewerScope.watchUserId(context)),
        child: const SizedBox(),
      ),
    ),
  );

  group('ViewerChangeListener (BRQ-01 S2, AC4)', () {
    testWidgets('does not report the viewer it is mounted with', (
      tester,
    ) async {
      final changes = <String?>[];
      await tester.pumpWidget(host(userId: null, changes: changes));
      expect(changes, isEmpty);
    });

    testWidgets('reports a sign-in and a sign-out, once each', (tester) async {
      final changes = <String?>[];
      const key = GlobalObjectKey('listener');
      await tester.pumpWidget(host(userId: null, changes: changes, key: key));

      await tester.pumpWidget(host(userId: 'u-1', changes: changes, key: key));
      await tester.pumpWidget(host(userId: 'u-1', changes: changes, key: key));
      await tester.pumpWidget(host(userId: null, changes: changes, key: key));

      expect(changes, ['u-1', null]);
    });

    testWidgets('reports another account replacing the first', (tester) async {
      final changes = <String?>[];
      const key = GlobalObjectKey('listener');
      await tester.pumpWidget(host(userId: 'u-1', changes: changes, key: key));

      await tester.pumpWidget(host(userId: 'u-2', changes: changes, key: key));

      expect(changes, ['u-2']);
    });

    testWidgets('a guest without a scope reads no viewer', (tester) async {
      String? seen = 'unset';
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            seen = CurrentViewerScope.watchUserId(context);
            return const SizedBox();
          },
        ),
      );
      expect(seen, isNull);
    });
  });
}
