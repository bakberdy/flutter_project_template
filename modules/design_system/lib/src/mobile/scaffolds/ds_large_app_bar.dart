import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/mobile/scaffolds/internal/ds_large_app_bar_layout.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/AppBar/Large` of page `03 — Base · Mobile`, for
/// `Scaffold.appBar`: the bar of the main sections.
///
/// 72 high under the top safe area on `Surface` (the background does not
/// change on scroll), padding 8 · 16 · 16 · 16; the [title] in
/// `headline/large` on one line with an ellipsis, then up to two [actions]
/// (Figma `Action 1/2`, 48 wide Text `DsIconButton`s), gap 8. No back
/// button (Figma). The title's text scale stops at 1.2 so the bar keeps
/// its height.
///
/// For a title that collapses into the compact bar as the page scrolls,
/// use `DsSliverLargeAppBar`; for a persistent search under it,
/// `DsPageHeader`.
class DsLargeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DsLargeAppBar({
    required this.title,
    this.actions = const [],
    super.key,
  });

  /// Figma `Title`.
  final String title;

  /// Figma `Action 1`, `Action 2`.
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(DsSize.appBarLarge);

  @override
  Widget build(BuildContext context) {
    assert(actions.length <= 2, 'Figma allows at most two actions');
    return SizedBox(
      height: DsSize.appBarLarge + MediaQuery.paddingOf(context).top,
      child: DsLargeAppBarLayout(title: title, actions: actions),
    );
  }
}
