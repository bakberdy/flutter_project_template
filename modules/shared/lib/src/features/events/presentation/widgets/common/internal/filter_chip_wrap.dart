import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/filter_option.dart';

/// The `Shared/Chip/Filter`s of a multi-choice filter group in rows that
/// wrap (gap 8), announced as one group named [semanticLabel] (the group
/// title); [onChanged] reports the id and its new selection.
class FilterChipWrap extends StatelessWidget {
  const FilterChipWrap({
    required this.semanticLabel,
    required this.options,
    required this.selectedIds,
    required this.onChanged,
    super.key,
  });

  final String semanticLabel;
  final List<FilterOption> options;
  final Set<String> selectedIds;
  final void Function(String id, bool selected) onChanged;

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
          DsFilterChip(
            label: option.label,
            selected: selectedIds.contains(option.id),
            onSelected: (selected) => onChanged(option.id, selected),
          ),
      ],
    ),
  );
}
