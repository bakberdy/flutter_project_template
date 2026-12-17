import 'dart:ui' show SemanticsRole;

import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/search/ds_search_result.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame `Result N` of `Shared/SearchQuickResults`: at least 48 high,
/// padding 12 · 16, gap 12, Corner/Medium 12; a 20 dp icon, one line of
/// `body/large` text that ellipsizes, and either a hugging `body/small`
/// meta label or a remove button at the end.
///
/// Hover, pressed and [highlighted] (Figma `Interaction=Focused`) paint a
/// state layer, the highlight also the 2 dp `Primary` ring; neither changes
/// the layout. A row with the 48 dp remove button keeps the 48 dp row
/// height: its vertical padding is 0 and its end padding 4, as the clear
/// button of `Shared/SearchBar`.
///
/// Semantics: a list item named by the text, valued by the meta label,
/// selected while highlighted; the remove button is its own node.
class DsSearchResultRow extends StatefulWidget {
  const DsSearchResultRow({
    required this.result,
    required this.icon,
    required this.highlighted,
    this.showMeta = true,
    this.onSelected,
    this.onRemove,
    super.key,
  });

  final DsSearchResult result;
  final DsIcons icon;
  final bool highlighted;
  final bool showMeta;
  final VoidCallback? onSelected;

  /// Non-null shows the remove button (Figma `Content=Recent`).
  final VoidCallback? onRemove;

  @override
  State<DsSearchResultRow> createState() => _DsSearchResultRowState();
}

class _DsSearchResultRowState extends State<DsSearchResultRow> {
  bool _hovered = false;
  bool _pressed = false;

  /// Whether the current press started on the remove button, which then
  /// owns it: the row paints no pressed layer.
  bool _pressOnRemove = false;

  @override
  void didUpdateWidget(DsSearchResultRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlighted && !oldWidget.highlighted) {
      // Keep the row chosen with the keyboard in view, for example in the
      // scrolling dropdown.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Scrollable.ensureVisible(context);
      });
    }
  }

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (value && _pressOnRemove) return;
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final text = context.dsText;
    final onSelected = widget.onSelected;
    final onRemove = widget.onRemove;
    final enabled = onSelected != null;
    final meta = widget.showMeta ? widget.result.meta : null;
    final highlighted = widget.highlighted;

    final double? layer;
    if (highlighted) {
      layer = DsState.focus;
    } else if (enabled && _pressed) {
      layer = DsState.pressed;
    } else if (enabled && _hovered) {
      layer = DsState.hover;
    } else {
      layer = null;
    }

    return Semantics(
      container: true,
      role: SemanticsRole.listItem,
      selected: highlighted,
      button: enabled,
      label: widget.result.text,
      value: meta,
      onTap: onSelected,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onSelected,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layer == null
                  ? null
                  : colors.onSurface.withValues(alpha: layer),
              shape: const RoundedRectangleBorder(
                borderRadius: DsShape.radiusMedium,
              ),
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: highlighted
                  ? ShapeDecoration(
                      shape: RoundedRectangleBorder(
                        borderRadius: DsShape.radiusMedium,
                        side: context.dsElevations.focusIndicator.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    )
                  : const BoxDecoration(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: DsSize.touchTargetMobile,
                ),
                child: Padding(
                  padding: onRemove == null
                      ? const EdgeInsets.symmetric(
                          horizontal: DsSpacing.spacing16,
                          vertical: DsSpacing.spacing12,
                        )
                      : const EdgeInsetsDirectional.only(
                          start: DsSpacing.spacing16,
                          end: DsSpacing.spacing4,
                        ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Row(
                      spacing: DsSpacing.spacing12,
                      children: [
                        DsIcon(
                          widget.icon,
                          size: DsSpacing.spacing20,
                          color: colors.onSurfaceVariant,
                        ),
                        Expanded(
                          child: ExcludeSemantics(
                            child: Text(
                              widget.result.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodyLarge?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                        ),
                        if (meta != null)
                          // Hugs its text, but never takes more than half
                          // of the row, so the result text keeps its room.
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth / 2,
                            ),
                            child: ExcludeSemantics(
                              child: Text(
                                meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        if (onRemove != null)
                          Listener(
                            onPointerDown: (_) => _pressOnRemove = true,
                            onPointerUp: (_) => _pressOnRemove = false,
                            onPointerCancel: (_) => _pressOnRemove = false,
                            child: DsIconButton(
                              icon: DsIcons.close,
                              type: DsButtonType.text,
                              semanticLabel: DesignSystemLocalizations.of(
                                context,
                              ).searchRemoveRecent,
                              onPressed: onRemove,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
