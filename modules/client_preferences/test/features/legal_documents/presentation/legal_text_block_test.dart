import 'package:client_preferences/src/features/legal_documents/presentation/helpers/legal_markdown.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/widgets/legal_text_block.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, String source) => tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      home: Scaffold(
        body: ListView(
          children: [
            for (final node in parseLegalMarkdown(source))
              LegalTextBlock(node: node),
          ],
        ),
      ),
    ),
  );

  testWidgets('a heading is announced as one', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, '## 1. Operator\n\nText.');

    expect(
      tester.getSemantics(find.text('1. Operator')),
      isSemantics(isHeader: true),
    );
    expect(find.text('Text.'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('emphasis, code and line breaks leave no marks', (tester) async {
    await pump(tester, 'The **main** *rule* `[IIN]`\nnext & last');

    expect(find.text('The main rule [IIN] next & last'), findsOneWidget);
  });

  testWidgets('lists keep their numbers and nesting', (tester) async {
    await pump(tester, '3. Three\n4. Four\n   - Inner\n\n- Dot');

    expect(find.text('3.'), findsOneWidget);
    expect(find.text('4.'), findsOneWidget);
    expect(find.text('Four'), findsOneWidget);
    expect(find.text('Inner'), findsOneWidget);
    expect(find.text('•'), findsNWidgets(2));
  });

  testWidgets('a table row names the column of every value', (tester) async {
    await pump(
      tester,
      '| Category | Data |\n| --- | --- |\n| Account | Phone |\n| Events | |',
    );

    expect(find.text('Category: Account'), findsOneWidget);
    expect(find.text('Data: Phone'), findsOneWidget);
    expect(find.text('Category: Events'), findsOneWidget);
    expect(find.textContaining('|'), findsNothing);
  });

  testWidgets('a link shows its address unless the words say it', (
    tester,
  ) async {
    await pump(
      tester,
      '[the law](https://adilet.zan.kz) [a@b.kz](mailto:a@b.kz) [§2](#two)',
    );

    expect(
      find.text('the law (https://adilet.zan.kz) a@b.kz §2'),
      findsOneWidget,
    );
  });

  testWidgets('quotes and code blocks keep their words', (tester) async {
    await pump(tester, '> Quoted\n\n```\ncode\n```');

    expect(find.text('Quoted'), findsOneWidget);
    expect(find.textContaining('code'), findsOneWidget);
  });

  test('the summary is plain text', () {
    expect(
      legalMarkdownToPlainText('We keep **little**.\n\nYou can `leave`.'),
      'We keep little.\nYou can leave.',
    );
  });
}
