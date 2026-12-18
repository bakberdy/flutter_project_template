import 'package:material_ui/material_ui.dart';

/// Keeps [child] where it is while the scroll view above it is pulled past
/// its start (the iOS bounce, the pull to refresh): the rest of the content
/// moves down, [child] does not.
///
/// It follows the nearest [Scrollable]; without overscroll, or on a platform
/// that clamps at the start, it changes nothing.
class OverscrollPin extends StatefulWidget {
  const OverscrollPin({required this.child, super.key});

  final Widget child;

  @override
  State<OverscrollPin> createState() => _OverscrollPinState();
}

class _OverscrollPinState extends State<OverscrollPin> {
  ScrollPosition? _position;

  /// How far the scroll view is pulled past its start, 0 or less.
  double _pulled = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _position) return;
    _position?.removeListener(_onScroll);
    _position = position?..addListener(_onScroll);
    _onScroll();
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final position = _position;
    // Content starts at 0, so pixels below 0 is the pull past the start.
    final pulled = position != null && position.hasPixels && position.pixels < 0
        ? position.pixels
        : 0.0;
    if (pulled == _pulled || !mounted) return;
    setState(() => _pulled = pulled);
  }

  @override
  Widget build(BuildContext context) {
    // The content below moves down by the pulled distance; going up by the
    // same distance keeps the child still on screen.
    return Transform.translate(offset: Offset(0, _pulled), child: widget.child);
  }
}
