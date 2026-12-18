import 'package:material_ui/material_ui.dart';

/// The state `Shared/SearchPanel` hands to the bar and to the results the
/// caller built: the row highlighted by the keyboard (Figma
/// `Interaction=Focused`) and whether the results are showing.
class DsSearchPanelScope extends InheritedWidget {
  const DsSearchPanelScope({
    required this.highlight,
    required this.expanded,
    required super.child,
    super.key,
  });

  /// Index of the highlighted row; null highlights none.
  final int? highlight;

  /// Whether the results are on screen; the field reports it as expanded.
  final bool expanded;

  /// The scope of the enclosing panel, or null outside a panel.
  static DsSearchPanelScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsSearchPanelScope>();

  @override
  bool updateShouldNotify(DsSearchPanelScope oldWidget) =>
      oldWidget.highlight != highlight || oldWidget.expanded != expanded;
}
