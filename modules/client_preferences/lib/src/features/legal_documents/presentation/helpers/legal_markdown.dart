import 'package:markdown/markdown.dart' as md;

/// Parses the Markdown of a legal text: CommonMark with tables.
List<md.Node> parseLegalMarkdown(String source) => md.Document(
  extensionSet: md.ExtensionSet.none,
  blockSyntaxes: const [md.TableSyntax()],
  encodeHtml: false,
).parse(source);

/// The words of [source] without the Markdown marks, one line per block.
String legalMarkdownToPlainText(String source) =>
    parseLegalMarkdown(source).map((node) => node.textContent).join('\n');
