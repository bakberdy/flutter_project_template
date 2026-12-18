import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:markdown/markdown.dart' as md;

/// One block of a legal text: a heading, a paragraph, a list, a quote or a
/// table. A block of any other kind is shown as a paragraph, so no words of
/// the document are ever lost.
class LegalTextBlock extends StatelessWidget {
  const LegalTextBlock({required this.node, super.key});

  final md.Node node;

  @override
  Widget build(BuildContext context) {
    final node = this.node;
    if (node is! md.Element) return _LegalParagraph(nodes: [node]);
    final children = node.children ?? const <md.Node>[];
    return switch (node.tag) {
      'h1' || 'h2' => _LegalHeading(nodes: children, main: true),
      'h3' || 'h4' || 'h5' || 'h6' => _LegalHeading(nodes: children),
      'ul' => _LegalList(items: children),
      'ol' => _LegalList(
        items: children,
        firstNumber: int.tryParse(node.attributes['start'] ?? '') ?? 1,
      ),
      'blockquote' => Padding(
        padding: const EdgeInsetsDirectional.only(
          start: DsSpacing.spacing16,
        ),
        child: _LegalFlow(nodes: children),
      ),
      'table' => _LegalTable(table: node),
      'hr' => const DsDivider(),
      _ => _LegalParagraph(nodes: children),
    };
  }
}

class _LegalHeading extends StatelessWidget {
  const _LegalHeading({required this.nodes, this.main = false});

  final List<md.Node> nodes;
  final bool main;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: _LegalParagraph(
      nodes: nodes,
      style: main ? context.dsText.titleMedium : context.dsText.titleSmall,
    ),
  );
}

class _LegalParagraph extends StatelessWidget {
  const _LegalParagraph({required this.nodes, this.style});

  final List<md.Node> nodes;

  /// `body/medium` by default.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(children: [for (final node in nodes) _span(node)]),
    style: (style ?? context.dsText.bodyMedium)?.copyWith(
      color: context.dsColors.onSurface,
    ),
  );

  static InlineSpan _span(md.Node node) {
    if (node is! md.Element) {
      // A line break in the source is a space (CommonMark soft break).
      return TextSpan(text: node.textContent.replaceAll('\n', ' '));
    }
    final children = [
      for (final child in node.children ?? const <md.Node>[]) _span(child),
    ];
    return switch (node.tag) {
      'br' => const TextSpan(text: '\n'),
      'strong' => TextSpan(
        style: const TextStyle(fontWeight: FontWeight.w700),
        children: children,
      ),
      'em' => TextSpan(
        style: const TextStyle(fontStyle: FontStyle.italic),
        children: children,
      ),
      'a' => TextSpan(
        children: [
          ...children,
          TextSpan(text: _address(node)),
        ],
      ),
      _ => TextSpan(children: children),
    };
  }

  /// The address of a link, after its words when they do not say it.
  static String _address(md.Element link) {
    final href = (link.attributes['href'] ?? '').replaceFirst('mailto:', '');
    final external = href.contains('://') || href.contains('@');
    return !external || link.textContent.contains(href) ? '' : ' ($href)';
  }
}

/// Blocks one under another. Inline nodes in a row (the text of a tight list
/// item) make one paragraph.
class _LegalFlow extends StatelessWidget {
  const _LegalFlow({required this.nodes});

  final List<md.Node> nodes;

  static const _blockTags = {
    'p',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'ul',
    'ol',
    'blockquote',
    'table',
    'hr',
    'pre',
  };

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[];
    var inline = <md.Node>[];
    void closeParagraph() {
      if (inline.any((node) => node.textContent.trim().isNotEmpty)) {
        blocks.add(_LegalParagraph(nodes: inline));
      }
      inline = [];
    }

    for (final node in nodes) {
      if (node is md.Element && _blockTags.contains(node.tag)) {
        closeParagraph();
        blocks.add(LegalTextBlock(node: node));
      } else {
        inline.add(node);
      }
    }
    closeParagraph();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: blocks,
    );
  }
}

class _LegalList extends StatelessWidget {
  const _LegalList({required this.items, this.firstNumber});

  final List<md.Node> items;

  /// Null for a bulleted list.
  final int? firstNumber;

  @override
  Widget build(BuildContext context) {
    final firstNumber = this.firstNumber;
    final elements = items.whereType<md.Element>().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: [
        for (final (index, item) in elements.indexed)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: DsSpacing.spacing8,
              children: [
                Text(
                  firstNumber == null ? '•' : '${firstNumber + index}.',
                  style: context.dsText.bodyMedium?.copyWith(
                    color: context.dsColors.onSurface,
                  ),
                ),
                Expanded(child: _LegalFlow(nodes: item.children ?? const [])),
              ],
            ),
          ),
      ],
    );
  }
}

/// A table on a phone: its columns do not fit side by side, so every row is a
/// group of «column: value» lines.
class _LegalTable extends StatelessWidget {
  const _LegalTable({required this.table});

  final md.Element table;

  static List<List<md.Element>> _rowsOf(md.Element element) => [
    for (final child in (element.children ?? const []).whereType<md.Element>())
      if (child.tag == 'tr')
        (child.children ?? const []).whereType<md.Element>().toList()
      else
        ..._rowsOf(child),
  ];

  @override
  Widget build(BuildContext context) {
    final rows = _rowsOf(table);
    if (rows.isEmpty) return const SizedBox.shrink();
    final header = rows.first;
    // A table with a header only still shows its words.
    if (rows.length == 1) {
      return _LegalFlow(
        nodes: [
          for (final cell in header) md.Element('p', cell.children ?? const []),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing12,
      children: [
        for (final row in rows.skip(1))
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing4,
            children: [
              for (final (column, cell) in row.indexed)
                if (cell.textContent.trim().isNotEmpty)
                  _LegalParagraph(
                    nodes: [
                      if (column < header.length &&
                          header[column].textContent.trim().isNotEmpty)
                        md.Element('strong', [
                          ...?header[column].children,
                          md.Text(': '),
                        ]),
                      ...?cell.children,
                    ],
                  ),
            ],
          ),
      ],
    );
  }
}
