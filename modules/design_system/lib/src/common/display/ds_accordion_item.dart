import 'package:flutter/widgets.dart';

/// One question of `Shared/AccordionList`: the `Title` and the `Content`
/// of its nested `Shared/Accordion`.
@immutable
class DsAccordionItem {
  const DsAccordionItem({
    required this.title,
    required this.content,
    this.id,
  });

  final String title;
  final Widget content;

  /// Identifies the item across rebuilds, so it stays open (and keeps its
  /// content state) when items are inserted, removed or reordered; null
  /// identifies it by its position.
  final Object? id;
}
