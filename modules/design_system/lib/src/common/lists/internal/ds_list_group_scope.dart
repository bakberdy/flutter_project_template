import 'package:material_ui/material_ui.dart';

/// Gives a row of a list group the corners it sits in: Corner/Large on
/// top for the first row, at the bottom for the last, none in between. The
/// row shapes its state layer and focus ring with it, so the ring is not
/// cut by the group's rounded surface.
class DsListGroupScope extends InheritedWidget {
  const DsListGroupScope({
    required this.radius,
    required super.child,
    super.key,
  });

  final BorderRadius radius;

  /// The corners of the enclosing group row; none outside a group.
  static BorderRadius radiusOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsListGroupScope>()?.radius ??
      BorderRadius.zero;

  @override
  bool updateShouldNotify(DsListGroupScope oldWidget) =>
      radius != oldWidget.radius;
}
