import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_actions.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_column.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_header.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// `Product/Desktop/FilterPanel`: the filter side panel of the desktop
/// layouts — the Web Admin user list with `AdminUserFilterContent`
/// (Figma `Status` All / Active / Blocked is that content's selection) or
/// the feed with `EventFilterContent`.
///
/// `Surface`, Corner/Large, padding 24, column gap 16: the header ([title]
/// `title/large`, optional [subtitle], Close), the [content] slot and the
/// actions under a 1 dp `Outline Variant` line, side by side in equal
/// halves (gap 12): `Button/Outlined` Medium [resetLabel] and
/// `Button/Primary` Medium [applyLabel]. A null [onReset] or [onApply]
/// disables its button; Close ([onClose]) is always there. With a height
/// bound the content scrolls between the fixed header and actions. Without
/// a width bound the panel takes the Figma 520.
///
/// [show] opens it over the page at the end edge, so the table behind it
/// keeps its width and its columns.
class DesktopFilterPanel extends StatelessWidget {
  const DesktopFilterPanel({
    required this.title,
    required this.content,
    required this.resetLabel,
    required this.onReset,
    required this.applyLabel,
    required this.onApply,
    required this.onClose,
    this.subtitle,
    super.key,
  }) : assert(title != '', 'The panel needs a title'),
       assert(
         resetLabel != '' && applyLabel != '',
         'Reset and Apply need labels',
       );

  /// For example «Фильтры».
  final String title;

  /// Optional line under the title; null or empty hides it.
  final String? subtitle;
  final Widget content;
  final String resetLabel;
  final VoidCallback? onReset;
  final String applyLabel;
  final VoidCallback? onApply;
  final VoidCallback onClose;

  /// Opens the panel [builder] returns over the page, at the end edge and as
  /// high as the window; completes when it is closed. [builder] gets `close`
  /// for the panel's Close and Apply; the scrim and Escape close it too.
  /// Focus moves into the panel and returns to the opener.
  ///
  /// The panel is built in its own route: read the bloc of the page before
  /// opening it, not from the context of [builder].
  static Future<void> show(
    BuildContext context, {
    required String semanticLabel,
    required Widget Function(BuildContext context, VoidCallback close) builder,
  }) => DsDrawer.show<void>(
    context,
    builder: (context) => Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: ColoredBox(
        color: context.dsColors.surface,
        // As high as the window, also when the filters are few.
        child: SizedBox(
          height: double.infinity,
          child: builder(context, () => Navigator.of(context).pop()),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ProductFallbackWidth(
    width: DsSize.filterPanelDesktopWidth,
    child: Material(
      color: context.dsColors.surface,
      shape: DsShape.shapeLarge,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.spacing24),
        child: PanelColumn(
          gap: DsSpacing.spacing16,
          header: [
            PanelHeader(
              title: title,
              subtitle: subtitle,
              titleStyle: context.dsText.titleLarge,
              onClose: onClose,
            ),
          ],
          body: content,
          footer: PanelActions(
            secondaryLabel: resetLabel,
            onSecondary: onReset,
            primaryLabel: applyLabel,
            onPrimary: onApply,
            stacked: false,
            divided: true,
          ),
        ),
      ),
    ),
  );
}
