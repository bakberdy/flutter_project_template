import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/navigation/ds_tab.dart';
import 'package:design_system/src/common/navigation/internal/ds_tab_item.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Appearance` of `Shared/Tabs`.
enum DsTabsAppearance {
  /// Label in `Primary` with a 2 dp bottom indicator on the selected tab.
  primary,

  /// Selected tab filled with `Primary`, Corner/Small.
  filled,
}

/// Figma property `Layout` of `Shared/Tabs`.
enum DsTabsLayout {
  /// Tabs share the width equally. With enlarged text, a row whose labels
  /// do not fit their shares becomes [scrollable] instead of ellipsizing.
  fixed,

  /// Tabs hug their labels and the row scrolls horizontally.
  scrollable,
}

/// `Shared/Tabs`: switches between 2 to 5 sections of one screen. Not for
/// the main navigation between screens.
///
/// A 48 high row on `Surface`, at least 240 wide. Tapping, Enter or Space
/// on an enabled unselected tab calls [onChanged] with its index; a
/// repeated tap keeps the selection. The group is one Tab stop (the
/// selected tab); while a tab has focus, the left and right arrows
/// (mirrored in RTL) move focus and selection to the neighbouring enabled
/// tab, and Home / End to the first / last enabled tab. While the
/// selected tab is disabled, Tab reaches the first enabled tab instead.
/// Screen readers get
/// a tab bar named [semanticLabel] with one tab per item. In the
/// scrollable layout the selected tab is scrolled into view.
class DsTabs extends StatefulWidget {
  const DsTabs({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.appearance = DsTabsAppearance.primary,
    this.layout = DsTabsLayout.fixed,
    this.semanticLabel,
    super.key,
  }) : assert(
         tabs.length >= 2 && tabs.length <= 5,
         'Tabs have 2 to 5 items',
       ),
       assert(
         selectedIndex >= 0 && selectedIndex < tabs.length,
         'selectedIndex must point to a tab',
       );

  /// Figma tabs 1–5 (`Show Tab 4` / `Show Tab 5` = a fourth / fifth item).
  final List<DsTab> tabs;

  /// Figma `Active`.
  final int selectedIndex;

  final ValueChanged<int> onChanged;

  final DsTabsAppearance appearance;
  final DsTabsLayout layout;

  /// Accessible name of the tab bar.
  final String? semanticLabel;

  @override
  State<DsTabs> createState() => _DsTabsState();
}

class _DsTabsState extends State<DsTabs> {
  final List<FocusNode> _nodes = [];
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _syncNodes();
    _revealSelected(animate: false);
  }

  @override
  void didUpdateWidget(DsTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.layout != widget.layout) {
      _revealSelected(animate: true);
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _syncNodes() {
    while (_nodes.length < widget.tabs.length) {
      _nodes.add(FocusNode(debugLabel: 'DsTab ${_nodes.length}'));
    }
    while (_nodes.length > widget.tabs.length) {
      // Still attached to the old item until this frame rebuilds it.
      final node = _nodes.removeLast();
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
    }
    final stop = _tabStop;
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != stop;
    }
  }

  /// The one tab Tab reaches: the selected tab, or the first enabled tab
  /// while the selected one is disabled; -1 when every tab is disabled.
  int get _tabStop {
    if (_isEnabled(widget.selectedIndex)) return widget.selectedIndex;
    return widget.tabs.indexWhere((tab) => tab.enabled);
  }

  /// Scrolls the row's own horizontal list (never an enclosing page) so
  /// the selected tab is centred, after this frame (Scrollable layout).
  void _revealSelected({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Only a row that scrolls has a position to move.
      if (!mounted || !_scroll.hasClients) return;
      final target = _nodes[widget.selectedIndex].context?.findRenderObject();
      if (target == null || !target.attached) return;
      final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      _scroll.position.ensureVisible(
        target,
        alignment: 0.5,
        duration: animate && !reduced
            ? DsMotion.durationMedium
            : DsMotion.durationReduced,
        curve: DsMotion.easingStandard,
      );
    });
  }

  bool _isEnabled(int index) => widget.tabs[index].enabled;

  void _select(int index) {
    if (index != widget.selectedIndex) widget.onChanged(index);
  }

  void _focusAndSelect(int index) {
    _nodes[index].requestFocus();
    _select(index);
  }

  /// Moves to the next enabled tab in reading order ([step] 1) or the
  /// previous one (-1) from the focused tab.
  void _move(int step) {
    final focused = _nodes.indexWhere((node) => node.hasFocus);
    if (focused < 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final delta = rtl ? -step : step;
    for (
      var index = focused + delta;
      index >= 0 && index < widget.tabs.length;
      index += delta
    ) {
      if (!_isEnabled(index)) continue;
      _focusAndSelect(index);
      return;
    }
  }

  /// Moves to the first ([last] false) or last enabled tab.
  void _jump({required bool last}) {
    if (!_nodes.any((node) => node.hasFocus)) return;
    final count = widget.tabs.length;
    for (var i = 0; i < count; i++) {
      final index = last ? count - 1 - i : i;
      if (!_isEnabled(index)) continue;
      _focusAndSelect(index);
      return;
    }
  }

  /// Whether every label fits an equal share of [width] uncut.
  bool _labelsFit(double width) {
    final filled = widget.appearance == DsTabsAppearance.filled;
    final count = widget.tabs.length;
    final gaps = filled ? DsSpacing.spacing8 * (count - 1) : 0.0;
    final padding = filled ? DsSpacing.spacing8 : DsSpacing.spacing16;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    var fits = true;
    for (final tab in widget.tabs) {
      painter
        ..text = TextSpan(
          text: tab.label,
          style: context.dsText.labelLarge,
        )
        ..layout();
      final badge = tab.badge;
      final badgeRoom = badge != null && badge.isVisible
          ? DsSpacing.spacing8 + DsSize.tabBadgeMaxWidth
          : 0.0;
      if (painter.width + badgeRoom + 2 * padding > (width - gaps) / count) {
        fits = false;
        break;
      }
    }
    painter.dispose();
    return fits;
  }

  @override
  Widget build(BuildContext context) {
    final fixed = widget.layout == DsTabsLayout.fixed;
    final enlarged = MediaQuery.textScalerOf(context).scale(1) > 1;
    return DsFiniteWidth(
      fallback: DsSize.tabsDefaultWidth,
      child: fixed && enlarged
          ? LayoutBuilder(
              builder: (context, constraints) => _TabsBar(
                tabs: widget.tabs,
                appearance: widget.appearance,
                selectedIndex: widget.selectedIndex,
                isEnabled: _isEnabled,
                focusNodes: _nodes,
                onSelect: _select,
                onMove: _move,
                onJump: _jump,
                scrollController: _scroll,
                scrollable: !_labelsFit(constraints.maxWidth),
                semanticLabel: widget.semanticLabel,
              ),
            )
          : _TabsBar(
              tabs: widget.tabs,
              appearance: widget.appearance,
              selectedIndex: widget.selectedIndex,
              isEnabled: _isEnabled,
              focusNodes: _nodes,
              onSelect: _select,
              onMove: _move,
              onJump: _jump,
              scrollController: _scroll,
              scrollable: !fixed,
              semanticLabel: widget.semanticLabel,
            ),
    );
  }
}

/// The row of tabs, scrolling sideways when [scrollable].
class _TabsBar extends StatelessWidget {
  const _TabsBar({
    required this.tabs,
    required this.appearance,
    required this.selectedIndex,
    required this.isEnabled,
    required this.focusNodes,
    required this.onSelect,
    required this.onMove,
    required this.onJump,
    required this.scrollController,
    required this.scrollable,
    this.semanticLabel,
  });

  final List<DsTab> tabs;
  final DsTabsAppearance appearance;
  final int selectedIndex;
  final bool Function(int index) isEnabled;
  final List<FocusNode> focusNodes;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onMove;
  final void Function({required bool last}) onJump;
  final ScrollController scrollController;
  final bool scrollable;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final filled = appearance == DsTabsAppearance.filled;
    final gap = filled ? DsSpacing.spacing8 : DsSpacing.spacing0;
    final children = <Widget>[
      for (var i = 0; i < tabs.length; i++) ...[
        if (i > 0 && gap > 0) SizedBox(width: gap),
        Flexible(
          fit: scrollable ? FlexFit.loose : FlexFit.tight,
          flex: scrollable ? 0 : 1,
          child: DsTabItem(
            tab: tabs[i],
            appearance: appearance,
            selected: i == selectedIndex,
            enabled: isEnabled(i),
            hug: scrollable,
            focusNode: focusNodes[i],
            onTap: () => onSelect(i),
          ),
        ),
      ],
    ];
    final bar = Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Row(
        mainAxisSize: scrollable ? MainAxisSize.min : MainAxisSize.max,
        children: children,
      ),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => onMove(1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => onMove(-1),
        const SingleActivator(LogicalKeyboardKey.home): () =>
            onJump(last: false),
        const SingleActivator(LogicalKeyboardKey.end): () => onJump(last: true),
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: DsSize.tabsMinWidth),
        child: ColoredBox(
          color: context.dsColors.surface,
          child: scrollable
              ? SingleChildScrollView(
                  controller: scrollController,
                  scrollDirection: Axis.horizontal,
                  child: bar,
                )
              : bar,
        ),
      ),
    );
  }
}
