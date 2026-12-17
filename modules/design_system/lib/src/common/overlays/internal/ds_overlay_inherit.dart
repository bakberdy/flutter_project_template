import 'package:design_system/src/common/overlays/internal/ds_overlay_scope.dart';
import 'package:material_ui/material_ui.dart';

/// The root of every design-system overlay route's content.
///
/// It gives the route the localizations, text direction and (when
/// [themes] is given) themes of the widget that opened it — a route is
/// built under its navigator, which may sit above the opener's
/// `Localizations` and `Theme` in nested apps such as the Widgetbook
/// catalogue — and offers the route to the panel through an unclaimed
/// `DsOverlayScope`.
class DsOverlayInherit extends StatelessWidget {
  const DsOverlayInherit({
    required this.opener,
    required this.child,
    this.themes,
    super.key,
  });

  /// The context the overlay was opened from.
  final BuildContext opener;

  final CapturedThemes? themes;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scoped = DsOverlayScope(
      route: ModalRoute.of(context),
      claimed: false,
      child: child,
    );
    if (!opener.mounted) return themes?.wrap(scoped) ?? scoped;
    final direction = Directionality.maybeOf(opener);
    // `Localizations` sets the direction of its locale; keep the opener's.
    final localized = Localizations.override(
      context: opener,
      child: direction == null
          ? scoped
          : Directionality(textDirection: direction, child: scoped),
    );
    return themes?.wrap(localized) ?? localized;
  }
}
