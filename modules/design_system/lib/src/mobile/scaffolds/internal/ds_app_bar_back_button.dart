import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:material_ui/material_ui.dart';

/// What the navigation button of `Mobile/AppBar/Compact` does.
enum DsAppBarNavigation {
  /// `Arrow Back`: leaves the page.
  back,

  /// `Close`: leaves a full-screen dialog route.
  close,

  /// `Menu`: opens the Scaffold's drawer.
  menu,
}

/// The navigation button of `Mobile/AppBar/Compact` (Figma
/// `Show Navigation`): a Text `Shared/IconButton`. [navigation] picks the
/// glyph and name (design-system "Back", "Close", "Open menu"); the back
/// arrow mirrors in RTL. Back and Close call [onPressed], or
/// `Navigator.maybePop` when it is null; Menu opens the drawer.
class DsAppBarBackButton extends StatelessWidget {
  const DsAppBarBackButton({
    this.navigation = DsAppBarNavigation.back,
    this.onPressed,
    super.key,
  });

  final DsAppBarNavigation navigation;
  final VoidCallback? onPressed;

  /// The button a bar shows, by Material's `AppBar` rule: none when
  /// [showBack] is false; Menu when the enclosing Scaffold has a drawer;
  /// otherwise, when the route can be dismissed or [showBack] is true,
  /// Close on a full-screen dialog route and Back elsewhere.
  static DsAppBarNavigation? resolve(BuildContext context, bool? showBack) {
    if (showBack == false) return null;
    if (Scaffold.maybeOf(context)?.hasDrawer ?? false) {
      return DsAppBarNavigation.menu;
    }
    final route = ModalRoute.of(context);
    if (showBack != true && !(route?.impliesAppBarDismissal ?? false)) {
      return null;
    }
    return route is PageRoute && route.fullscreenDialog
        ? DsAppBarNavigation.close
        : DsAppBarNavigation.back;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    final (icon, label) = switch (navigation) {
      DsAppBarNavigation.back => (DsIcons.arrowBack, l10n.appBarBack),
      DsAppBarNavigation.close => (DsIcons.close, l10n.appBarClose),
      DsAppBarNavigation.menu => (DsIcons.menu, l10n.appBarMenu),
    };
    final action = navigation == DsAppBarNavigation.menu
        ? () => Scaffold.of(context).openDrawer()
        : onPressed ?? () => Navigator.maybePop(context);
    return Transform.flip(
      flipX:
          navigation == DsAppBarNavigation.back &&
          Directionality.of(context) == TextDirection.rtl,
      child: DsIconButton(
        icon: icon,
        semanticLabel: label,
        type: DsButtonType.text,
        onPressed: action,
      ),
    );
  }
}
