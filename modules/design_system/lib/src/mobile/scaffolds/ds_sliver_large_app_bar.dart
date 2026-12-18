import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/mobile/scaffolds/internal/ds_large_app_bar_layout.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// `Mobile/AppBar/Large` as a sliver whose title collapses with scroll.
///
/// At the top of a `CustomScrollView` it is the 72 high large bar; as the
/// content scrolls it shrinks to the 52 high compact bar
/// (`Mobile/AppBar/Compact`) and stays pinned: the large title moves up
/// and fades out, the compact title fades in centred, the actions move to
/// the compact positions. Once collapsed with content under it the bar
/// turns `Surface Container`. With reduced motion the titles switch
/// without a fade. Parts and rules as `DsLargeAppBar`.
class DsSliverLargeAppBar extends StatelessWidget {
  const DsSliverLargeAppBar({
    required this.title,
    this.actions = const [],
    super.key,
  });

  /// Figma `Title`.
  final String title;

  /// Figma `Action 1`, `Action 2`.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    assert(actions.length <= 2, 'Figma allows at most two actions');
    return SliverPersistentHeader(
      pinned: true,
      delegate: _LargeAppBarDelegate(
        title: title,
        actions: actions,
        topPadding: MediaQuery.paddingOf(context).top,
      ),
    );
  }
}

class _LargeAppBarDelegate extends SliverPersistentHeaderDelegate {
  const _LargeAppBarDelegate({
    required this.title,
    required this.actions,
    required this.topPadding,
  });

  final String title;
  final List<Widget> actions;
  final double topPadding;

  @override
  double get minExtent => topPadding + DsSize.appBarCompact;

  @override
  double get maxExtent => topPadding + DsSize.appBarLarge;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = maxExtent - minExtent;
    return DsLargeAppBarLayout(
      title: title,
      actions: actions,
      collapse: shrinkOffset / range,
      scrolledUnder: overlapsContent || shrinkOffset > range,
    );
  }

  @override
  bool shouldRebuild(_LargeAppBarDelegate oldDelegate) =>
      title != oldDelegate.title ||
      !listEquals(actions, oldDelegate.actions) ||
      topPadding != oldDelegate.topPadding;
}
