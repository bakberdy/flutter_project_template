import 'package:design_system/src/common/selection/internal/ds_selection_control.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

export '../actions/support/action_harness.dart' show isEllipsized, pumpAction;

/// A label that wraps at every tested width.
const longText =
    'Получать уведомления о новых записях, об ответах на мои заявки и об '
    'изменениях в записях, на которые я подписан';

/// A stretched column, the way a form gives a control its width.
Widget stretched(Widget child) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [child],
);

/// The row of the only Checkbox, Radio or Switch.
final Finder selectionControl = find.byType(DsSelectionControl);

/// Records the values a callback receives.
class Calls<T> {
  final List<T> values = [];

  void add(T value) => values.add(value);
}
