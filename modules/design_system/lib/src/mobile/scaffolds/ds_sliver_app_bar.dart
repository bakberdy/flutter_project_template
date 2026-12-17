import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/mobile/scaffolds/internal/ds_app_bar_back_button.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/AppBar/Compact` as a sliver: pinned at the top of a
/// `CustomScrollView`, `Surface Container` once content scrolls under it.
/// Same parts and rules as `DsAppBar`.
class DsSliverAppBar extends StatelessWidget {
  const DsSliverAppBar({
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
  Widget build(BuildContext context) {
    assert(actions.length <= 2, 'Figma allows at most two actions');
    final navigation = DsAppBarBackButton.resolve(context, showBack);
    return SliverAppBar(
      pinned: true,
      // SliverAppBar does not read the theme's toolbar height.
      toolbarHeight: DsSize.appBarCompact,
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
