import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

void main() {
  group('DsAvatar', () {
    testWidgets('progress draws a determinate ring; null spins', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsAvatar(name: 'Б Е', loading: true, progress: 0.4),
      );
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        0.4,
      );
      expect(
        tester.getSemantics(find.byType(DsAvatar)).value,
        'Loading',
      );
      await pumpAction(tester, const DsAvatar(name: 'Б Е', loading: true));
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        isNull,
      );
      handle.dispose();
    });

    testWidgets('only a dot badge fits the slot', (tester) async {
      await pumpAction(
        tester,
        const DsAvatar(name: 'Б Е', badge: DsBadge.count(3)),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('without alt or name it is left out of semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(tester, const DsAvatar());
      expect(
        find.descendant(
          of: find.byType(DsAvatar),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && (widget.properties.image ?? false),
          ),
        ),
        findsNothing,
      );
      handle.dispose();
    });
  });

  group('DsAvatarStack', () {
    testWidgets('draws every avatar Small with a border', (tester) async {
      await pumpAction(
        tester,
        const DsAvatarStack(
          avatars: [
            DsAvatar(size: DsAvatarSize.extraLarge, name: 'А Б'),
            DsAvatar(name: 'В Г'),
          ],
        ),
      );
      for (final avatar in tester.widgetList<DsAvatar>(
        find.byType(DsAvatar),
      )) {
        expect(avatar.size, DsAvatarSize.small);
        expect(avatar.showBorder, isTrue);
      }
      expect(
        tester.getSize(find.byType(DsAvatar).first),
        const Size.square(32),
      );
    });

    testWidgets('an empty overflow is skipped; "+N" is read without a name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsAvatarStack(
          avatars: [DsAvatar(name: 'А Б')],
          overflow: '',
        ),
      );
      expect(find.text(''), findsNothing);
      await pumpAction(
        tester,
        const DsAvatarStack(
          avatars: [DsAvatar(name: 'А Б')],
          overflow: '+3',
        ),
      );
      expect(find.bySemanticsLabel('+3'), findsOneWidget);
      expect(find.bySemanticsLabel('А Б'), findsNothing);
      handle.dispose();
    });
  });

  group('DsBadge', () {
    test('isVisible: a dot always, a count above 0', () {
      expect(const DsBadge.dot().isVisible, isTrue);
      expect(const DsBadge.count(1).isVisible, isTrue);
      expect(const DsBadge.count(0).isVisible, isFalse);
    });
  });

  group('DsStatusLabel', () {
    testWidgets('lays out in an unbounded width', (tester) async {
      await pumpAction(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [DsStatusLabel(label: 'Активен')],
        ),
        layout: (child) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: child,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Активен'), findsOneWidget);
    });
  });
}
