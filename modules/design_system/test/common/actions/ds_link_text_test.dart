import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  const before = 'Продолжая, вы принимаете ';
  const rules = 'Правила сообщества';
  const middle = ' и ';
  const policy = 'Политику конфиденциальности сервиса';

  List<DsTextPart> parts({
    VoidCallback? onRules,
    VoidCallback? onPolicy,
  }) => [
    const DsPlainPart(before),
    DsLinkPart(label: rules, onPressed: onRules),
    const DsPlainPart(middle),
    DsLinkPart(label: policy, onPressed: onPolicy),
  ];

  RenderParagraph paragraph(WidgetTester tester) =>
      tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(DsLinkText),
          matching: find.byType(RichText),
        ),
      );

  Offset centerOf(WidgetTester tester, String part) {
    final render = paragraph(tester);
    final start = render.text.toPlainText().indexOf(part);
    final box = render
        .getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + part.length),
        )
        .first;
    return render.localToGlobal(box.toRect().center);
  }

  TextSpan spanOf(WidgetTester tester, String label) {
    TextSpan? found;
    paragraph(tester).text.visitChildren((span) {
      if (span is TextSpan && span.text == label) {
        found = span;
        return false;
      }
      return true;
    });
    return found ?? (throw StateError('No span "$label"'));
  }

  testWidgets('one paragraph that wraps, links in Primary', (tester) async {
    await pumpAction(
      tester,
      DsLinkText(
        parts: parts(onRules: () {}, onPolicy: () {}),
      ),
      width: 240,
    );
    final render = paragraph(tester);
    expect(render.maxLines, isNull);
    expect(
      render.text.toPlainText(),
      '$before$rules$middle$policy',
    );
    // Wrapped onto several lines of body/medium (20).
    expect(render.size.height, greaterThan(40));
    final context = tester.element(find.byType(DsLinkText));
    expect(spanOf(tester, rules).style?.color, context.dsColors.primary);
    expect(spanOf(tester, rules).style?.decoration, TextDecoration.none);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tap on a link opens only that link', (tester) async {
    var opened = <String>[];
    await pumpAction(
      tester,
      DsLinkText(
        parts: parts(
          onRules: () => opened.add('rules'),
          onPolicy: () => opened.add('policy'),
        ),
      ),
      width: 1200,
    );
    await tester.tapOnText(find.textRange.ofSubstring(rules));
    await tester.tapOnText(find.textRange.ofSubstring(policy));
    await tester.tapOnText(find.textRange.ofSubstring('Продолжая'));
    expect(opened, ['rules', 'policy']);
    opened = [];
  });

  testWidgets('links are links in semantics, a disabled one is not', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpAction(
      tester,
      DsLinkText(parts: parts(onRules: () {})),
      width: 1200,
    );
    expect(
      find.semantics.byPredicate(
        (node) =>
            node.label == rules &&
            node.getSemanticsData().flagsCollection.isLink,
      ),
      findsOne,
    );
    expect(
      find.semantics.byPredicate(
        (node) =>
            node.label.contains(policy) &&
            node.getSemanticsData().flagsCollection.isLink,
      ),
      findsNothing,
    );
    semantics.dispose();
  });

  testWidgets('underlined while hovered', (tester) async {
    await pumpAction(
      tester,
      DsLinkText(
        parts: parts(onRules: () {}, onPolicy: () {}),
      ),
      width: 1200,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(
      location: centerOf(tester, rules),
    );
    addTearDown(mouse.removePointer);
    await tester.pumpAndSettle();
    expect(spanOf(tester, rules).style?.decoration, TextDecoration.underline);
    expect(spanOf(tester, policy).style?.decoration, TextDecoration.none);
  });

  testWidgets('Tab reaches each link in reading order, Enter opens it', (
    tester,
  ) async {
    final opened = <String>[];
    await pumpAction(
      tester,
      DsLinkText(
        parts: parts(
          onRules: () => opened.add('rules'),
          onPolicy: () => opened.add('policy'),
        ),
      ),
      width: 1200,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, ['rules', 'policy']);
  });
}
