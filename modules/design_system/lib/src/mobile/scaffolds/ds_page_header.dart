import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/PageHeader` of page `03 — Base · Mobile`: an app bar with a
/// persistent search under it, on `Surface`.
///
/// [appBar] is Figma's `AppBar` instance swap — `DsLargeAppBar` (the
/// default) or `DsAppBar`; it keeps the top safe area. [search] is
/// Figma `Show Search` (null hides the block): normally a
/// `DsSearchBar`, inset 16 at the sides and the bottom. The header hugs
/// its height, so it sits at the top of a page body (a `Column`, or a
/// `SliverToBoxAdapter`) rather than in `Scaffold.appBar`.
class DsPageHeader extends StatelessWidget {
  const DsPageHeader({required this.appBar, this.search, super.key});

  /// Figma `AppBar`.
  final PreferredSizeWidget appBar;

  /// Figma `Persistent Search`; null is `Show Search` off.
  final Widget? search;

  @override
  Widget build(BuildContext context) {
    final search = this.search;
    return ColoredBox(
      color: context.dsColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          appBar,
          if (search != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DsSpacing.spacing16,
                DsSpacing.spacing0,
                DsSpacing.spacing16,
                DsSpacing.spacing16,
              ),
              child: search,
            ),
        ],
      ),
    );
  }
}
