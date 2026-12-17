import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/desktop/layout/internal/ds_skip_link.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:material_ui/material_ui.dart';

/// Figma property `Container` of `Desktop/PageLayout`: the maximum width
/// of the body (Foundations `03 · Content Containers`).
enum DsPageContainer {
  /// 720: reading pages and forms.
  reading(DsSize.pageContainerReading),

  /// 1200: most pages.
  standard(DsSize.pageContainerStandard),

  /// Fluid: wide tables (with their own horizontal scroll).
  wide(double.infinity);

  const DsPageContainer(this.maxWidth);

  final double maxWidth;
}

/// `Desktop/PageLayout` of page `02 — Base · Desktop`: the frame of a web
/// page or admin screen — navigation, header and the content area.
///
/// A row on `Surface`: the [navigation] slot (full height; Figma
/// `Desktop/NavigationRail`, the product Sidebar in apps), then a column
/// of the [header] slot and the content area. The content area has the
/// layout margin on every side and centres the [body] in a column of at
/// most [container]'s width. Missing slots take no space (Figma `Show
/// Navigation`, `Show Header`).
///
/// Breakpoints follow the layout's own width: below 1200 [compactNavigation]
/// (the Rail, when [navigation] is the Sidebar) replaces [navigation] if
/// given; the margin is 32 from 1200, 24 from 600 and 16 below (Foundations
/// layout grid, Global Rules Compact < 600).
///
/// With [scrollable] the content area scrolls vertically while the header
/// and the navigation stay; with [scrollable] false the body gets the
/// bounded area (for a table that scrolls itself).
///
/// Accessibility: the navigation is a `navigation` landmark and the content
/// area the `main` landmark; Tab goes navigation → header → body. The first
/// Tab stop and the first node for screen readers is a "Skip to main
/// content" link at the top start, drawn only while focused, that moves
/// focus to the first focusable widget of the body in reading order (or
/// the content area itself) and scrolls it into view. Needs bounded
/// constraints (a page); asserts otherwise.
class DsPageLayout extends StatefulWidget {
  const DsPageLayout({
    required this.body,
    this.container = DsPageContainer.reading,
    this.navigation,
    this.compactNavigation,
    this.header,
    this.scrollable = true,
    super.key,
  });

  /// Figma `Body`.
  final Widget body;

  /// Figma `Container`.
  final DsPageContainer container;

  /// Figma `Navigation`; none when null.
  final Widget? navigation;

  /// Navigation below 1200 dp; [navigation] when null.
  final Widget? compactNavigation;

  /// Figma `Header`, sticky above the content; none when null.
  final Widget? header;

  final bool scrollable;

  @override
  State<DsPageLayout> createState() => _DsPageLayoutState();
}

class _DsPageLayoutState extends State<DsPageLayout> {
  final FocusNode _main = FocusNode(
    debugLabel: 'DsPageLayout main',
    skipTraversal: true,
  );

  @override
  void dispose() {
    _main.dispose();
    super.dispose();
  }

  /// Focuses the first control of the body in reading order (or the
  /// content area) and scrolls it into view.
  void _skipToMain() {
    final target = _FirstInReadingOrder().of(_main) ?? _main
      ..requestFocus();
    final context = target.context;
    if (context != null && target != _main) {
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      assert(
        constraints.hasBoundedWidth && constraints.hasBoundedHeight,
        'DsPageLayout is a page: give it bounded width and height '
        '(a Scaffold body or a SizedBox), not a scroll view or a Row.',
      );
      final width = constraints.maxWidth;
      final margin = width >= DsSize.breakpointLarge
          ? DsSpacing.spacing32
          : width >= DsSize.breakpointMedium
          ? DsSpacing.spacing24
          : DsSpacing.spacing16;
      final navigation = width >= DsSize.breakpointLarge
          ? widget.navigation
          : widget.compactNavigation ?? widget.navigation;
      final header = widget.header;

      final column = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.container.maxWidth),
        child: widget.scrollable
            ? SizedBox(width: double.infinity, child: widget.body)
            : SizedBox.expand(child: widget.body),
      );
      final content = widget.scrollable
          ? SingleChildScrollView(
              padding: EdgeInsets.all(margin),
              child: Align(alignment: Alignment.topCenter, child: column),
            )
          : Padding(
              padding: EdgeInsets.all(margin),
              child: Align(alignment: Alignment.topCenter, child: column),
            );

      final main = Semantics(
        container: true,
        role: SemanticsRole.main,
        child: Focus(focusNode: _main, child: content),
      );

      return ColoredBox(
        color: context.dsColors.surface,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Stack(
              children: [
                // Semantics order follows the skip link's sort key, not
                // the paint order of the stack.
                Semantics(
                  sortKey: const OrdinalSortKey(1),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (navigation != null)
                        FocusTraversalOrder(
                          order: const NumericFocusOrder(1),
                          child: FocusTraversalGroup(
                            child: Semantics(
                              container: true,
                              role: SemanticsRole.navigation,
                              child: navigation,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (header != null)
                              FocusTraversalOrder(
                                order: const NumericFocusOrder(2),
                                child: FocusTraversalGroup(child: header),
                              ),
                            Expanded(
                              child: FocusTraversalOrder(
                                order: const NumericFocusOrder(3),
                                child: FocusTraversalGroup(child: main),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: DsSpacing.spacing8,
                  start: DsSpacing.spacing8,
                  child: FocusTraversalOrder(
                    order: const NumericFocusOrder(0),
                    child: Semantics(
                      sortKey: const OrdinalSortKey(0),
                      child: DsSkipLink(
                        label: context.designL10n.pageLayoutSkipToContent,
                        onPressed: _skipToMain,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Reading order of the focusable widgets under a node; exposes the
/// policy's protected sort for the skip link.
class _FirstInReadingOrder extends ReadingOrderTraversalPolicy {
  _FirstInReadingOrder();

  /// The first focusable descendant of [node] in reading order.
  FocusNode? of(FocusNode node) =>
      sortDescendants(node.traversalDescendants, node).firstOrNull;
}
