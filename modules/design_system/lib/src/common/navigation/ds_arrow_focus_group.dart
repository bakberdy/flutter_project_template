import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Moves keyboard focus between the focusable items of [child] with the
/// arrow keys of [axis]: ← / → for a horizontal group (the arrow moves
/// focus the way it points on screen, so it is mirrored in RTL), ↑ / ↓ for
/// a vertical one. Items are ordered by their centre along [axis], ties by
/// the other axis. At the first and last item the key is left to the
/// enclosing widgets. The newly focused item is scrolled into view. Tab
/// still visits every item.
///
/// Used by the navigation shells (rail, sidebar, bottom navigation), whose
/// items are separate Tab stops. Public so that the shells of the `shared`
/// package can use it.
class DsArrowFocusGroup extends StatelessWidget {
  const DsArrowFocusGroup({
    required this.axis,
    required this.child,
    super.key,
  });

  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (node, event) {
      if (event is KeyUpEvent) return KeyEventResult.ignored;
      final step = switch (event.logicalKey) {
        LogicalKeyboardKey.arrowRight when axis == Axis.horizontal => 1,
        LogicalKeyboardKey.arrowLeft when axis == Axis.horizontal => -1,
        LogicalKeyboardKey.arrowDown when axis == Axis.vertical => 1,
        LogicalKeyboardKey.arrowUp when axis == Axis.vertical => -1,
        _ => 0,
      };
      if (step == 0) return KeyEventResult.ignored;
      return _move(node, step)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    },
    child: child,
  );

  /// Focuses the item next to the focused one along [axis] on screen;
  /// false when there is none in that direction.
  bool _move(FocusNode group, int step) {
    final items = <(Offset, FocusNode)>[];
    for (final node in group.traversalDescendants) {
      final box = node.context?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      items.add((box.localToGlobal(box.size.center(Offset.zero)), node));
    }
    final horizontal = axis == Axis.horizontal;
    items.sort((a, b) {
      final main = horizontal
          ? a.$1.dx.compareTo(b.$1.dx)
          : a.$1.dy.compareTo(b.$1.dy);
      if (main != 0) return main;
      return horizontal
          ? a.$1.dy.compareTo(b.$1.dy)
          : a.$1.dx.compareTo(b.$1.dx);
    });
    final current = items.indexWhere((item) => item.$2.hasPrimaryFocus);
    if (current < 0) return false;
    final next = current + step;
    if (next < 0 || next >= items.length) return false;
    final target = items[next].$2..requestFocus();
    final context = target.context;
    if (context != null) Scrollable.ensureVisible(context);
    return true;
  }
}
