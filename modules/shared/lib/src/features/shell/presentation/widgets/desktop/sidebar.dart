import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';

/// `Product/Desktop/Sidebar`: the navigation of the desktop admin app
/// (BRQ-13).
///
/// A full-height column on `Surface Container Low`, gap 16. `Layout=
/// Expanded` (264 wide, padding 12 · 16): a header row with [brand]
/// (`title/large-emphasized`, `Primary`) and the collapse button, the
/// [sectionLabel] (`label/medium`, `On Surface Variant`) and the
/// [destinations] as horizontal `Shared/NavigationItem`s 4 apart, and the
/// footer (a divider, then what [footerBuilder] builds). `Layout=Compact`
/// (88 wide, padding 12): the expand button and icon-only items whose
/// labels become tooltips and accessible names.
///
/// [collapsed] null lets the sidebar follow the window: compact below
/// [DsSize.breakpointLarge] (1200), expanded from it; true / false fix
/// the layout. The collapse / expand button is shown only when
/// [onCollapsedChanged] is given and reports the new value. Tapping a
/// destination calls [onSelected] with its index; [selectedIndex] null
/// selects nothing. The whole sidebar scrolls when the height is short;
/// ↑ / ↓ move focus between the destinations, Tab visits each one. A 1 dp
/// `Outline Variant` line runs along its end edge (as on the rail). Screen
/// readers get a navigation group named [semanticLabel] (default «Основная
/// навигация»).
class Sidebar extends StatelessWidget {
  const Sidebar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.brand,
    this.sectionLabel,
    this.footerBuilder,
    this.collapsed,
    this.onCollapsedChanged,
    this.semanticLabel,
    this.landmark = true,
    super.key,
  }) : assert(destinations.length >= 1, 'A sidebar needs a destination'),
       assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < destinations.length),
         'selectedIndex must point to a destination',
       );

  /// Figma `Destinations` (exposed `Shared/NavigationItem`s).
  final List<DsNavigationDestination> destinations;

  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  /// Figma `Brand`, shown only while expanded.
  final String? brand;

  /// Figma `Section label`, shown only while expanded.
  final String? sectionLabel;

  /// Builds the rows under the footer divider (for example the account
  /// menu); `compact` tells whether the sidebar is in its compact layout,
  /// so a row can drop its label. Null: no footer.
  final Widget Function(BuildContext context, bool compact)? footerBuilder;

  /// Figma `Layout`: true compact, false expanded, null by window width.
  final bool? collapsed;

  final ValueChanged<bool>? onCollapsedChanged;

  /// Accessible name of the navigation group; null uses the shared
  /// "Main navigation".
  final String? semanticLabel;

  /// Whether the sidebar is a `navigation` landmark of its own. Pass false
  /// inside `DsPageLayout`, whose navigation slot is already one, and
  /// name that landmark instead (two unnamed landmarks are an error).
  final bool landmark;

  /// Whether a sidebar with [collapsed] shows its compact layout in
  /// [context].
  static bool isCompact(BuildContext context, {bool? collapsed}) =>
      collapsed ?? MediaQuery.sizeOf(context).width < DsSize.breakpointLarge;

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context, collapsed: collapsed);
    final footerBuilder = this.footerBuilder;
    final items = DsArrowFocusGroup(
      axis: Axis.vertical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing4,
        children: [
          for (var i = 0; i < destinations.length; i++)
            DsNavigationItem(
              label: destinations[i].label,
              icon: destinations[i].icon,
              selectedIcon: destinations[i].selectedIcon,
              selected: i == selectedIndex,
              badge: destinations[i].badge,
              showLabel: !compact,
              onPressed: destinations[i].enabled ? () => onSelected(i) : null,
            ),
        ],
      ),
    );
    final sectionLabel = this.sectionLabel;
    final viewport = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: [
        if (!compact && sectionLabel != null)
          Text(
            sectionLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.dsText.labelMedium?.copyWith(
              color: context.dsColors.onSurfaceVariant,
            ),
          ),
        items,
      ],
    );
    return Semantics(
      role: landmark ? SemanticsRole.navigation : null,
      container: landmark,
      explicitChildNodes: landmark,
      label: landmark
          ? semanticLabel ?? context.l10n.shellMainNavigation
          : null,
      child: Container(
        width: compact
            ? DsSize.sidebarCompactWidth
            : DsSize.sidebarExpandedWidth,
        // The end line matches `Desktop/NavigationRail` (Figma draws the
        // Sidebar without one; it separates it from a `Surface` page).
        color: context.dsColors.surfaceContainerLow,
        // Painted over the edge so it takes no layout room (Figma strokes
        // do not either).
        foregroundDecoration: BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(color: context.dsColors.outlineVariant),
          ),
        ),
        padding: compact
            ? const EdgeInsets.all(DsSpacing.spacing12)
            : const EdgeInsets.symmetric(
                horizontal: DsSpacing.spacing16,
                vertical: DsSpacing.spacing12,
              ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bounded = constraints.hasBoundedHeight;
            final column = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing16,
              children: [
                if (onCollapsedChanged != null || (!compact && brand != null))
                  _SidebarHeader(
                    brand: brand,
                    compact: compact,
                    onCollapsedChanged: onCollapsedChanged,
                  ),
                if (bounded) Expanded(child: viewport) else viewport,
                if (footerBuilder != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: DsSpacing.spacing8,
                    children: [
                      const DsDivider(),
                      footerBuilder(context, compact),
                    ],
                  ),
              ],
            );
            if (!bounded) return column;
            // Fills the height (footer at the bottom) when it fits, scrolls
            // as a whole when not.
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(child: column),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Figma `Header`: the brand and the collapse button (expanded) or the
/// expand button (compact). Draws nothing when it has neither.
class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({
    required this.brand,
    required this.compact,
    required this.onCollapsedChanged,
  });

  final String? brand;
  final bool compact;
  final ValueChanged<bool>? onCollapsedChanged;

  @override
  Widget build(BuildContext context) {
    final brand = this.brand;
    final onCollapsedChanged = this.onCollapsedChanged;
    final toggle = onCollapsedChanged == null
        ? null
        : DsIconButton(
            icon: compact ? DsIcons.arrowForward : DsIcons.arrowBack,
            type: DsButtonType.text,
            semanticLabel: compact
                ? context.l10n.shellSidebarExpand
                : context.l10n.shellSidebarCollapse,
            onPressed: () => onCollapsedChanged(!compact),
          );
    if (compact) return Center(child: toggle);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DsSize.buttonMedium),
      child: Row(
        spacing: DsSpacing.spacing8,
        children: [
          Expanded(
            child: brand == null
                ? const SizedBox.shrink()
                : Text(
                    brand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.dsTextEmphasized.titleLarge.copyWith(
                      color: context.dsColors.primary,
                    ),
                  ),
          ),
          ?toggle,
        ],
      ),
    );
  }
}
