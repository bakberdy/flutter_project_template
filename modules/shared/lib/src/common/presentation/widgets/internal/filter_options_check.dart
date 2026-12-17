import 'package:shared/src/common/presentation/widgets/filter_option.dart';

/// Debug checks of a filter group: at least one option, unique ids and
/// selected ids that are among the options. Returns true so it can sit in
/// an `assert`.
bool checkFilterOptions(
  String group,
  List<FilterOption> options,
  Iterable<String> selectedIds,
) {
  assert(options.isNotEmpty, '$group needs at least one option');
  final ids = options.map((option) => option.id).toSet();
  assert(ids.length == options.length, '$group option ids must be unique');
  assert(
    selectedIds.every(ids.contains),
    'Selected $group ids must be among its options',
  );
  return true;
}
