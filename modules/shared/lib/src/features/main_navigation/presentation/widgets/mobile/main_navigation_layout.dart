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
/// rotation), so the tabs below keep their state. Beside the rail it loses
/// the start-side safe-area padding the rail already keeps. The bottom bar
/// floats over [body] (`Scaffold.extendBody`). [navigationVisible] false
/// hides either (a pushed route that covers the navigation).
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
            child: _BodyPadding(besideRail: rail, child: body),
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

/// The media of [child] as the scaffold gives it (with the floating bar's
/// height in the bottom padding), less the start-side padding when it sits
/// [besideRail]. Always in the tree, so [child] keeps its place.
class _BodyPadding extends StatelessWidget {
  const _BodyPadding({required this.besideRail, required this.child});

  final bool besideRail;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return MediaQuery(
      data: besideRail
          ? media.removePadding(removeLeft: ltr, removeRight: !ltr)
          : media,
      child: child,
    );
  }
}
