import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the pages at [DsSize.pageMaxWidth] and centers them, so on a tablet
/// the screens do not stretch edge to edge; the sides take the page color.
/// Where the main navigation is a rail (`DsWindowSize.usesNavigationRail`),
/// the pages may be wider by the rail, so a tab keeps a page's width beside
/// it.
///
/// The margins at the sides count against the horizontal safe-area padding
/// (a notch in landscape): a page that is already clear of the notch does
/// not pad itself again.
class PageWidthLimit extends StatelessWidget {
  const PageWidthLimit({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxWidth = context.dsWindowSize.usesNavigationRail
        ? DsSize.pageMaxWidth + DsSize.navigationRailWidth
        : DsSize.pageMaxWidth;
    final media = MediaQuery.of(context);
    final margin = math.max<double>(0, (media.size.width - maxWidth) / 2);
    EdgeInsets inset(EdgeInsets padding) => padding.copyWith(
      left: math.max<double>(0, padding.left - margin),
      right: math.max<double>(0, padding.right - margin),
    );
    return ColoredBox(
      color: context.dsColors.surface,
      child: Align(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: MediaQuery(
            data: media.copyWith(
              padding: inset(media.padding),
              viewPadding: inset(media.viewPadding),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
