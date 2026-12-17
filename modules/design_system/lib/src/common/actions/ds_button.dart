import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_styles.dart';
import 'package:design_system/src/common/actions/internal/ds_cell_action_scope.dart';
import 'package:design_system/src/common/actions/internal/ds_loading_content.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type`: the four component sets `Shared/Button/Primary`,
/// `/Secondary`, `/Outlined` and `/Text`; also `Shared/IconButton`.
enum DsButtonType { primary, secondary, outlined, text }

/// Figma property `Size` of `Shared/Button/*`: visual height 40 / 48 / 64.
enum DsButtonSize {
  /// Inside cards, list rows, toolbars and filters. The touch target stays
  /// 48 dp.
  small(DsSize.buttonSmall, DsSpacing.spacing8, DsSpacing.spacing24),

  /// The main action of a screen; the default.
  medium(
    DsSize.buttonMedium,
    DsSpacing.spacing12,
    DsSpacing.spacing24,
  ),

  /// Showcase only.
  large(DsSize.buttonLarge, DsSpacing.spacing20, DsSpacing.spacing32);

  const DsButtonSize(this.minHeight, this.verticalPadding, this.sidePadding);

  final double minHeight;
  final double verticalPadding;
  final double sidePadding;
}

/// Figma property `Tone` of `Shared/Button/*` and `Shared/IconButton`.
enum DsActionTone {
  normal,

  /// Error roles, for actions that delete or block.
  destructive,
}

/// `Shared/Button/Primary`, `/Secondary`, `/Outlined` and `/Text` of page
/// `01 — Base · Shared`.
///
/// By default ([expand] true) it takes all the width its parent allows,
/// with the content centred and the label taking the space between the
/// icons. Where the width is unbounded, for example directly inside a
/// `Row`, it hugs its content instead of failing. With [expand] false it
/// hugs its content (at least 64 wide, Figma `HUG`) unless the parent
/// forces a width.
/// Heights are minimums: with large text the button grows instead of
/// clipping, and the label stays on one line with an ellipsis.
///
/// [onPressed] null is Figma `Availability=Disabled`. While [loading] the
/// spinner covers the hidden label, so the size does not change, and taps
/// are ignored.
class DsButton extends StatelessWidget {
  const DsButton({
    required this.label,
    required this.onPressed,
    this.type = DsButtonType.primary,
    this.size = DsButtonSize.medium,
    this.tone = DsActionTone.normal,
    this.loading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = true,
    this.semanticLabel,
    this.semanticHint,
    this.focusNode,
    super.key,
  }) : assert(label != '', 'A button needs a label');

  /// Figma `Label`.
  final String label;
  final VoidCallback? onPressed;
  final DsButtonType type;
  final DsButtonSize size;
  final DsActionTone tone;

  /// Figma `Loading`.
  final bool loading;

  /// Figma `Leading Icon`; null is `Show Leading Icon` off.
  final DsIcons? leadingIcon;

  /// Figma `Trailing Icon`; null is `Show Trailing Icon` off.
  final DsIcons? trailingIcon;

  /// Fills the parent's width horizontally (Figma `FILL`); false hugs the
  /// content (Figma `HUG`). Defaults to true (founder decision
  /// 2026-11-19). Falls back to hugging where the width is unbounded.
  final bool expand;

  /// Accessible name replacing the visible [label] when the label is an
  /// abbreviation (for example «Русский» for a language button «RU»).
  final String? semanticLabel;

  /// What pressing the button does, when the label does not say it (for
  /// example «Выбрать язык»).
  final String? semanticHint;

  /// Lets the caller return keyboard focus to the button, for example
  /// when a panel it opened closes.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final style = DsActionStyles.of(
      context.dsColors,
      type: type,
      tone: tone,
      enabled: enabled,
    );
    final leadingIcon = this.leadingIcon;
    final trailingIcon = this.trailingIcon;

    final content = IntrinsicWidth(
      child: Row(
        spacing: DsSpacing.spacing8,
        children: [
          if (leadingIcon != null) DsIcon(leadingIcon),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.dsText.labelLarge?.copyWith(
                color: style.content,
              ),
            ),
          ),
          if (trailingIcon != null) DsIcon(trailingIcon),
        ],
      ),
    );

    final button = DsActionFrame(
      style: style,
      shape: DsShape.shapeFull,
      enabled: enabled,
      busy: loading,
      onTap: onPressed,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      focusNode: focusNode,
      minSize: Size(DsSize.buttonMinWidth, size.minHeight),
      padding: EdgeInsets.symmetric(
        horizontal: type == DsButtonType.text && DsCellActionScope.of(context)
            ? DsSpacing.spacing8
            : size.sidePadding,
        vertical: size.verticalPadding,
      ),
      child: ExcludeSemantics(
        excluding: semanticLabel != null,
        child: loading
            ? DsLoadingContent(color: style.content, child: content)
            : content,
      ),
    );

    return expand ? _FillBoundedWidth(child: button) : button;
  }
}

/// Gives its child the parent's maximum width when that width is bounded,
/// and lets it hug otherwise, so an expanded button never fails in a `Row`.
class _FillBoundedWidth extends SingleChildRenderObjectWidget {
  const _FillBoundedWidth({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFillBoundedWidth();
}

class _RenderFillBoundedWidth extends RenderProxyBox {
  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints.tighten(width: constraints.maxWidth)
      : constraints;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = child.size;
  }

  /// Forwards hits without checking this box's own bounds, so the 48 dp
  /// touch target of a Small button still works outside its visual box.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null || !child.hitTest(result, position: position)) {
      return false;
    }
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return child.getDryLayout(_childConstraints(constraints));
  }
}
