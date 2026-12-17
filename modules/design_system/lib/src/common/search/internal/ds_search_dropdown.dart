import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Places the results of `Shared/SearchPanel` below the search bar, above
/// the page content (Figma's absolutely positioned `Results`): [gap] under
/// the bar, as wide as the bar, scrolling when the space below the bar is
/// shorter than the results. [info] is the layout of the bar from
/// `OverlayPortal.overlayChildLayoutBuilder`.
class DsSearchDropdown extends StatelessWidget {
  const DsSearchDropdown({
    required this.info,
    required this.gap,
    required this.child,
    super.key,
  });

  final OverlayChildLayoutInfo info;
  final double gap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final transform = info.childPaintTransform;
    // The bar is not painted (for example scrolled into a zero-size box).
    if (transform.determinant() == 0) return const SizedBox.shrink();

    final barSize = info.childSize;
    final overlayRect = MediaQuery.paddingOf(context).deflateRect(
      MediaQuery.viewInsetsOf(context).deflateRect(
        Offset.zero & info.overlaySize,
      ),
    );
    final overlayInBar = MatrixUtils.transformRect(
      transform.clone()..invert(),
      overlayRect,
    );
    final top = barSize.height + gap;
    final maxHeight = math.max(0, overlayInBar.bottom - top).toDouble();

    return Transform(
      transform: transform.clone()..translateByDouble(0, top, 0, 1),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: barSize.width,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    );
  }
}
