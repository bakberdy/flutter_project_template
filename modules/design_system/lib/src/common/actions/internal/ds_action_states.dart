import 'package:material_ui/material_ui.dart';

/// What a `DsActionFrame` with `delegateStates` hands to its content:
/// the resolved `State Layer` color (null when no interaction) and whether
/// the keyboard focus ring shows, so a part of the content (for example the
/// indicator of a vertical navigation item) can paint them itself.
class DsActionStates extends InheritedWidget {
  const DsActionStates({
    required this.stateLayer,
    required this.focusRing,
    required super.child,
    super.key,
  });

  final Color? stateLayer;

  /// The focus ring side to draw, or null while it is hidden.
  final BorderSide? focusRing;

  static DsActionStates? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsActionStates>();

  @override
  bool updateShouldNotify(DsActionStates oldWidget) =>
      stateLayer != oldWidget.stateLayer || focusRing != oldWidget.focusRing;
}
