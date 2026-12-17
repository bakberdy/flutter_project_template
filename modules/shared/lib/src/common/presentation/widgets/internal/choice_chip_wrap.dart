import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/filter_option.dart';

/// The `Shared/Chip/Choice`s of a single-choice group in rows that wrap
/// (gap 8), announced as one group named [semanticLabel] (the group title).
/// A tap on another chip calls [onSelected] with its id; a repeated tap on
/// the selected chip does nothing, except on [reselectableId], which calls
/// [onReselected] (for example own dates reopening the range picker).
class ChoiceChipWrap extends StatelessWidget {
  const ChoiceChipWrap({
    required this.semanticLabel,
    required this.options,
    required this.selectedId,
    required this.onSelected,
    this.reselectableId,
    this.onReselected,
    super.key,
  });

  final String semanticLabel;
  final List<FilterOption> options;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final String? reselectableId;
  final VoidCallback? onReselected;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: Wrap(
      spacing: DsSpacing.spacing8,
      runSpacing: DsSpacing.spacing8,
      children: [
        for (final option in options)
          DsChoiceChip(
            label: option.label,
            semanticLabel: option.semanticLabel,
            selected: option.id == selectedId,
            onSelected: () => onSelected(option.id),
            onReselected: option.id == reselectableId ? onReselected : null,
          ),
      ],
    ),
  );
}
