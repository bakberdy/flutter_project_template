import 'package:flutter/widgets.dart';

/// Marks the actions of a `DsTable` cell: a text button there has 8 at
/// its sides instead of 24, so its label lines up with the column header
/// and the row has room for more than one action. The Cancel button of a
/// `DsSearchHeader` uses it too, to leave the width to the field.
class DsCellActionScope extends InheritedWidget {
  const DsCellActionScope({required super.child, super.key});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsCellActionScope>() != null;

  @override
  bool updateShouldNotify(DsCellActionScope oldWidget) => false;
}
