import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  testWidgets('semanticLabel replaces the label, semanticHint is added', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpAction(
      tester,
      DsButton(
        label: 'RU',
        onPressed: noop,
        type: DsButtonType.text,
        semanticLabel: 'Русский',
        semanticHint: 'Выбрать язык',
      ),
    );
    expect(find.bySemanticsLabel('Русский'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('RU')), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Русский')),
      isSemantics(
        label: 'Русский',
        hint: 'Выбрать язык',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('without them: the label, no hint', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpAction(tester, DsButton(label: 'Продолжить', onPressed: noop));
    final node = tester.getSemantics(find.bySemanticsLabel('Продолжить'));
    expect(node, isSemantics(label: 'Продолжить', isButton: true));
    expect(node.hint, isEmpty);
    handle.dispose();
  });
}
