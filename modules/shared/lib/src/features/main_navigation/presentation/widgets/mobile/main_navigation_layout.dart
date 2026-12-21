import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/features/main_navigation/presentation/widgets/mobile/bottom_navigation.dart';

/// The main shell's layout: [body] with the main navigation, a
/// [BottomNavigation] in a compact, tall window (a phone in portrait) and a
/// [DsNavigationRail] along the start edge in every other window (a tablet,
/// a phone in landscape; `DsWindowSize.usesNavigationRail`).
///
/// [body] keeps its place in the tree when the window changes class (a
/// rotation), so the tabs below keep their state. It stays at
/// `DsSize.pageMaxWidth`, centred in the space beside the rail, and beside
/// the rail it loses the start-side safe-area padding the rail already
/// keeps. The bottom bar floats over [body] (`Scaffold.extendBody`).
/// [navigationVisible] false hides either (a pushed route that covers the
/// navigation).
///
/// Tapping a destination calls [onSelected] with its index, also for the
/// selected one (a screen can scroll to its top).
class MainNavigationLayout extends StatelessWidget {
  const MainNavigationLayout({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
    this.navigationVisible = true,
    super.key,
  });

  final List<DsNavigationDestination> destinations;

  /// Null selects nothing.
  final int? selectedIndex;

  final ValueChanged<int> onSelected;

  final Widget body;

  final bool navigationVisible;

  static const _railKey = ValueKey('rail');
  static const _bodyKey = ValueKey('body');

  @override
  Widget build(BuildContext context) {
    final rail = navigationVisible && context.dsWindowSize.usesNavigationRail;
    final bar = navigationVisible && !rail;
    return Scaffold(
      extendBody: true,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rail)
            DsNavigationRail(
              key: _railKey,
              destinations: destinations,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
              semanticLabel: context.l10n.shellMainNavigation,
            ),
          Expanded(
            key: _bodyKey,
            child: _BodyFrame(besideRail: rail, child: body),
          ),
        ],
      ),
      bottomNavigationBar: bar
          ? BottomNavigation(
              destinations: destinations,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
            )
          : null,
    );
  }
}

/// [child] at a readable width: up to `DsSize.pageMaxWidth`, centred in the
/// space the shell leaves beside the rail, so on a tablet the rail sits at the
/// window edge and the page does not stretch.
///
/// The media of [child] is the one the scaffold gives it (with the floating
/// bar's height in the bottom padding), less the start-side padding when it
/// sits [besideRail] and less the side margins this frame leaves (a notch the
/// page is already clear of). Always in the tree, so [child] keeps its place.
class _BodyFrame extends StatelessWidget {
  const _BodyFrame({required this.besideRail, required this.child});

  final bool besideRail;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return LayoutBuilder(
      builder: (context, constraints) {
        final margin = math.max<double>(
          0,
          (constraints.maxWidth - DsSize.pageMaxWidth) / 2,
        );
        EdgeInsets inset(EdgeInsets padding) {
          final railClear = besideRail
              ? padding.copyWith(
                  left: ltr ? 0 : padding.left,
                  right: ltr ? padding.right : 0,
                )
              : padding;
          return railClear.copyWith(
            left: math.max<double>(0, railClear.left - margin),
            right: math.max<double>(0, railClear.right - margin),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          child: MediaQuery(
            data: media.copyWith(
              padding: inset(media.padding),
              viewPadding: inset(media.viewPadding),
            ),
            child: child,
          ),
        );
      },
    );
  }
}
