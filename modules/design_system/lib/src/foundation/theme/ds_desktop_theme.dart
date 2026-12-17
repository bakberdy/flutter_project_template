import 'package:flutter/widgets.dart';

/// Marks the desktop app (the Web Admin) below it, so the components both
/// apps share take their desktop look there without a parameter at every
/// call. The mobile app has none and looks as before.
///
/// Below it:
/// - the picker fields (`DsSelectField`, `DsDateField`,
///   `DsDateRangeField`, `DsTimeField`) look like a `DsTextField`:
///   the label above, the value in a 48 high pill over the whole width, the
///   helper or error under it;
/// - `DsPasswordField` and a filled `DsSearchBar` are 48 high, like
///   the fields and buttons beside them;
/// - the action of `DsStateView` hugs its label;
/// - `DsStatusLabel` has no stroke: in dense tables a normal state such
///   as "Active" must not stand out more than a warning;
/// - `DsBanner` is tinted with the colour of its tone, so an error does
///   not look like a note.
///
/// An `InheritedTheme`: dialogs, drawers and popovers opened below it
/// capture it.
class DsDesktopTheme extends InheritedTheme {
  const DsDesktopTheme({required super.child, super.key});

  /// Whether [context] is in the desktop app.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsDesktopTheme>() != null;

  @override
  bool updateShouldNotify(DsDesktopTheme oldWidget) => false;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      DsDesktopTheme(child: child);
}
