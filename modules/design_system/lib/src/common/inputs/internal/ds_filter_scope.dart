import 'package:flutter/widgets.dart';

/// Marks the controls of a `Desktop/FilterRow`: a picker field below it
/// puts its label above a pill that fills the field, and a segmented
/// control is as high as that pill, so the controls of the row share one
/// label position, one height and one baseline.
///
/// Set only by `DsFilterRow` (desktop); everywhere else the components
/// keep their own layout.
class DsFilterScope extends InheritedWidget {
  const DsFilterScope({required super.child, super.key});

  /// Whether [context] is inside a filter row.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsFilterScope>() != null;

  @override
  bool updateShouldNotify(DsFilterScope oldWidget) => false;
}
