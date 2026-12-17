import 'package:design_system/src/common/display/ds_accordion.dart';
import 'package:design_system/src/common/display/ds_accordion_item.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// How many items of `Shared/AccordionList` may be open at once.
enum DsAccordionListMode {
  /// Opening an item closes the open one (Figma `Single Open`).
  single,

  /// Items open and close independently (Figma `Multiple Open`).
  multiple,
}

/// `Shared/AccordionList`: [items] as `Shared/Accordion`s in a column with
/// gap 8, filling the width it is given.
///
/// The list keeps which items are open, starting from [initiallyExpanded]
/// (indexes into [items], read once), and tracks them by
/// [DsAccordionItem.id] (else by position). It reports the positions of
/// the open items to [onExpansionChanged] after every change, including
/// the ones it makes itself when items go away, move, or the [mode]
/// becomes single. `Availability=Disabled` ([enabled] false) draws
/// every item disabled and ignores input.
class DsAccordionList extends StatefulWidget {
  const DsAccordionList({
    required this.items,
    this.mode = DsAccordionListMode.single,
    this.initiallyExpanded = const {},
    this.enabled = true,
    this.onExpansionChanged,
    super.key,
  });

  final List<DsAccordionItem> items;
  final DsAccordionListMode mode;
  final Set<int> initiallyExpanded;

  /// Figma `Availability`.
  final bool enabled;

  /// Called with the indexes of the open items after each change.
  final ValueChanged<Set<int>>? onExpansionChanged;

  @override
  State<DsAccordionList> createState() => _DsAccordionListState();
}

class _DsAccordionListState extends State<DsAccordionList> {
  /// Ids of the open items ([DsAccordionItem.id], else the position).
  late Set<Object> _open = _prune(
    widget.items,
    widget.mode,
    {
      for (final index in widget.initiallyExpanded)
        if (index >= 0 && index < widget.items.length)
          _idOf(widget.items, index),
    },
  );

  static Object _idOf(List<DsAccordionItem> items, int index) =>
      items[index].id ?? index;

  /// [open] without ids that are no longer in [items], and at most one
  /// (the first in list order) in single mode.
  static Set<Object> _prune(
    List<DsAccordionItem> items,
    DsAccordionListMode mode,
    Set<Object> open,
  ) {
    final kept = [
      for (var index = 0; index < items.length; index++)
        if (open.contains(_idOf(items, index))) _idOf(items, index),
    ];
    return switch (mode) {
      DsAccordionListMode.single => kept.take(1).toSet(),
      DsAccordionListMode.multiple => kept.toSet(),
    };
  }

  /// Positions of the open items in [items].
  static Set<int> _indexes(List<DsAccordionItem> items, Set<Object> open) => {
    for (var index = 0; index < items.length; index++)
      if (open.contains(_idOf(items, index))) index,
  };

  @override
  void didUpdateWidget(DsAccordionList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = _indexes(oldWidget.items, _open);
    _open = _prune(widget.items, widget.mode, _open);
    final after = _indexes(widget.items, _open);
    if (before.length == after.length && before.containsAll(after)) return;
    // The list changed the open set itself; report it after this build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onExpansionChanged?.call(Set.unmodifiable(after));
    });
  }

  void _onChanged(int index, bool open) {
    final id = _idOf(widget.items, index);
    setState(() {
      _open = switch ((widget.mode, open)) {
        (_, false) => {..._open}..remove(id),
        (DsAccordionListMode.single, true) => {id},
        (DsAccordionListMode.multiple, true) => {..._open, id},
      };
    });
    widget.onExpansionChanged?.call(
      Set.unmodifiable(_indexes(widget.items, _open)),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: DsSpacing.spacing8,
    children: [
      for (final (index, item) in widget.items.indexed)
        DsAccordion(
          key: ValueKey(_idOf(widget.items, index)),
          title: item.title,
          content: item.content,
          expanded: _open.contains(_idOf(widget.items, index)),
          onExpansionChanged: widget.enabled
              ? (open) => _onChanged(index, open)
              : null,
        ),
    ],
  );
}
