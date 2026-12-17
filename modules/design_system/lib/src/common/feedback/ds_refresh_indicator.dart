import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The one pull-to-refresh of the app: wrap the scroll view of a screen that
/// reloads its content.
///
/// The stock Flutter [RefreshIndicator] with the app's colors: a `Primary`
/// ring on a transparent background, the same on every platform and screen.
/// It appears [displacement] below [edgeOffset] from the top of the scroll
/// view; a screen with a header that stays put while the page is pulled
/// passes the header's height as [edgeOffset], so the spinner opens beneath
/// it instead of over it.
///
/// [onRefresh] completes when the reload ends; the spinner goes away then.
/// The scroll view needs `AlwaysScrollableScrollPhysics` to be pulled when
/// its content is short.
class DsRefreshIndicator extends StatelessWidget {
  const DsRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
    this.displacement = DsSpacing.spacing40,
    super.key,
  });

  /// Reloads the content; completes when the request ends.
  final RefreshCallback onRefresh;

  /// The scroll view.
  final Widget child;

  /// Distance of the spinner's start from the top of the scroll view.
  final double edgeOffset;

  /// Distance of the spinner from [edgeOffset] while it spins.
  final double displacement;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return RefreshIndicator(
      onRefresh: onRefresh,
      edgeOffset: edgeOffset,
      displacement: displacement,
      color: scheme.primary,
      backgroundColor: scheme.surface.withValues(alpha: 0),
      elevation: 0,
      child: child,
    );
  }
}
