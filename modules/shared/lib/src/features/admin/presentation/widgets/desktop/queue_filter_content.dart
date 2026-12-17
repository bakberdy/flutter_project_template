import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/filter_option.dart';
import 'package:shared/src/common/presentation/widgets/internal/choice_chip_wrap.dart';
import 'package:shared/src/common/presentation/widgets/internal/filter_options_check.dart';

/// One single-choice group of `QueueFilterContent`: its [title], the
/// [options] (the caller includes "All") and the selected option's id.
@immutable
class QueueFilterGroup {
  const QueueFilterGroup({
    required this.title,
    required this.options,
    required this.selectedId,
    required this.onSelected,
  });

  final String title;
  final List<FilterOption> options;
  final String selectedId;
  final ValueChanged<String> onSelected;
}

/// `Product/Desktop/Moderation/QueueFilterContent`: the filters of the
/// moderation queue (admin app only), the content of
/// `DesktopFilterPanel` (BRQ-13 S1 step 2). Each [groups] entry (item
/// kind, case kind, severity, status, assignee) is a `DsFilterGroup` of
/// `Shared/Chip/Choice`s where one option is always selected, and
/// [overdueOnlyLabel] is a `DsCheckbox` below them. Ids must be unique
/// per group and the selected id one of them (asserted).
class QueueFilterContent extends StatelessWidget {
  const QueueFilterContent({
    required this.groups,
    required this.overdueOnlyLabel,
    required this.overdueOnly,
    required this.onOverdueOnlyChanged,
    super.key,
  });

  final List<QueueFilterGroup> groups;
  final String overdueOnlyLabel;
  final bool overdueOnly;
  final ValueChanged<bool> onOverdueOnlyChanged;

  @override
  Widget build(BuildContext context) {
    assert(
      groups.every(
        (group) => checkFilterOptions(group.title, group.options, [
          group.selectedId,
        ]),
      ),
      'Filter options are checked inside',
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        for (final group in groups)
          DsFilterGroup(
            title: group.title,
            content: ChoiceChipWrap(
              semanticLabel: group.title,
              options: group.options,
              selectedId: group.selectedId,
              onSelected: group.onSelected,
            ),
          ),
        DsCheckbox(
          selection: overdueOnly
              ? DsCheckboxSelection.checked
              : DsCheckboxSelection.unchecked,
          label: overdueOnlyLabel,
          onChanged: onOverdueOnlyChanged,
        ),
      ],
    );
  }
}
