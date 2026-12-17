import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/filter_option.dart';
import 'package:shared/src/common/presentation/widgets/internal/choice_chip_wrap.dart';
import 'package:shared/src/common/presentation/widgets/internal/filter_options_check.dart';

/// `Product/Desktop/Admin/UserFilterContent`: the user filter of the Web
/// Admin (admin app only), the content of `DesktopFilterPanel`.
///
/// BRQ-13 S3 lists users by search (phone, display name, user ID, event ID —
/// the screen's search bar) with their status, so the content is one
/// `Shared/FilterGroup` [statusTitle] («Статус участника») with the
/// caller's [statusOptions] («Все статусы», «Активные»,
/// «Заблокированные») as `Shared/Chip/Choice`s: one is always selected and
/// the selection is announced, a repeated tap on the selected status
/// reports nothing, and the chips form a group named by [statusTitle]
/// (Figma draws full-width buttons, decision
/// F10). There is no gender or age filter and none of the other Figma
/// groups (decision F3). Ids must be unique and [selectedStatusId] one of
/// them (asserted).
class AdminUserFilterContent extends StatelessWidget {
  const AdminUserFilterContent({
    required this.statusTitle,
    required this.statusOptions,
    required this.selectedStatusId,
    required this.onStatusChanged,
    super.key,
  });

  final String statusTitle;
  final List<FilterOption> statusOptions;
  final String selectedStatusId;
  final ValueChanged<String> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    assert(
      checkFilterOptions('Status', statusOptions, [selectedStatusId]),
      'Filter options are checked inside',
    );
    return DsFilterGroup(
      title: statusTitle,
      content: ChoiceChipWrap(
        semanticLabel: statusTitle,
        options: statusOptions,
        selectedId: selectedStatusId,
        onSelected: onStatusChanged,
      ),
    );
  }
}
