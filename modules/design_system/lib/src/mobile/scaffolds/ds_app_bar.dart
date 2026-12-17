import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/mobile/scaffolds/internal/ds_app_bar_back_button.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/AppBar/Compact` of page `03 — Base · Mobile`, for
/// `Scaffold.appBar`: the bar of inner pages.
///
/// A Material `AppBar` dressed by the theme: 52 high under the top
/// safe area on `Surface`, turning `Surface Container` while content
/// scrolls under it (Figma `Scroll=Scrolled`); the [title] on one line with
/// an ellipsis, centred across the bar.
///
/// Figma `Show Navigation`, by Material's rule: a menu button when the
/// Scaffold has a drawer; otherwise, when the route can be dismissed (or
/// [showBack] is true), a close button on a full-screen dialog route and a
/// back button elsewhere; [showBack] false hides it. Back and close call
/// [onBack], or `Navigator.maybePop` when that is null. The title's text
/// scale stops at 1.2, as on every design-system app bar. Figma `Action 1` / `Action 2`:
/// up to two [actions], normally Text `DsIconButton`s.
///
/// For a `CustomScrollView` use `DsSliverAppBar`.
class DsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DsAppBar({
    required this.title,
    this.showBack,
    this.onBack,
    this.actions = const [],
    super.key,
  });

  /// Figma `Title`.
  final String title;

  /// Figma `Show Navigation`; null follows the drawer / route rule, true
  /// forces the button, false hides it.
  final bool? showBack;

  /// Replaces `Navigator.maybePop` on the back button.
  final VoidCallback? onBack;

  /// Figma `Action 1`, `Action 2`.
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(DsSize.appBarCompact);

  @override
  Widget build(BuildContext context) {
    assert(actions.length <= 2, 'Figma allows at most two actions');
    final navigation = DsAppBarBackButton.resolve(context, showBack);
    return AppBar(
      automaticallyImplyLeading: false,
      leading: navigation == null
          ? null
          : DsAppBarBackButton(navigation: navigation, onPressed: onBack),
      title: MediaQuery.withClampedTextScaling(
        maxScaleFactor: DsSize.appBarMaxTextScale,
        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      actions: actions,
    );
  }
}
