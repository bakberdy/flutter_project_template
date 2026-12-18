import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/overlays/ds_overlay_action.dart';
import 'package:design_system/src/common/overlays/ds_overlay_tone.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_action_button.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_close_button.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_header.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_icon_badge.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/mobile/overlays/internal/ds_drag_handle.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Mobile/BottomSheet`.
enum DsBottomSheetSize {
  /// Hugs its content: a short choice (up to five items), a message.
  medium,

  /// Fills the window height: long lists, forms, search; the body
  /// scrolls and the actions stay at the bottom.
  expanded,
}

/// Figma property `Type` of `Mobile/BottomSheet`.
enum DsBottomSheetType {
  /// Title, text and / or slot on `Surface`.
  sheet,

  /// A centred icon badge, title and description on `Surface Container
  /// Lowest`: the mobile confirmation of an irreversible action.
  alert,
}

/// `Mobile/BottomSheet`: a modal panel at the bottom of the window, at most
/// 640 wide, Corner/Extra-large on top, with a handle, a header, a body
/// (text [content] and / or the [child] slot) that scrolls when long, and
/// up to two Medium actions stacked over the full width (Primary, then
/// Secondary).
///
/// The close button shows only without actions (Figma v1.2: the second
/// action closes) unless [showClose] says otherwise. Actions close the
/// sheet with their value. Open it with [DsBottomSheet.show]; the panel
/// itself has no route and can be shown inline.
class DsBottomSheet<T> extends StatelessWidget {
  const DsBottomSheet({
    this.title,
    this.content,
    this.child,
    this.size = DsBottomSheetSize.medium,
    this.type = DsBottomSheetType.sheet,
    this.tone = DsOverlayTone.info,
    this.showIcon = true,
    this.showHandle = true,
    this.showClose,
    this.scrollable = true,
    this.primaryAction,
    this.secondaryAction,
    super.key,
  }) : assert(
         scrollable ||
             (size == DsBottomSheetSize.expanded &&
                 type == DsBottomSheetType.sheet),
         'Only an expanded Sheet hands its slot the height to scroll itself',
       ),
       assert(
         type == DsBottomSheetType.sheet || title != null,
         'An alert sheet needs a title',
       ),
       assert(
         secondaryAction == null || primaryAction != null,
         'A secondary action needs a primary action',
       );

  /// Figma `Title`; an Alert needs one.
  final String? title;

  /// Figma `Content` (Sheet) or `Description` (Alert); null is
  /// `Show Content=false`.
  final String? content;

  /// Figma `Slot`: a menu, a list or a form; null is `Show Slot=false`.
  final Widget? child;

  final DsBottomSheetSize size;
  final DsBottomSheetType type;

  /// Figma `Tone` of the Alert type (its icon badge).
  final DsOverlayTone tone;

  /// Figma `Show Icon` of the Alert type.
  final bool showIcon;

  /// Figma `Show Handle`.
  final bool showHandle;

  /// Figma `Show Close`; null shows it only without actions, and never
  /// when not [scrollable] (that slot brings its own header and Close).
  final bool? showClose;

  /// False (expanded Sheet only) gives [child] the remaining height instead
  /// of a scroll view, for a slot that scrolls itself and keeps its own
  /// actions in view (for example a filter panel).
  final bool scrollable;

  /// Figma `Primary action`; null with [secondaryAction] null is
  /// `Show Actions=false`.
  final DsOverlayAction<T>? primaryAction;

  /// Figma `Secondary action`.
  final DsOverlayAction<T>? secondaryAction;

  /// Opens the sheet from [builder] above a scrim and completes with the
  /// value of the action that closed it (null for close, the scrim, a drag
  /// down, Escape or back).
  ///
  /// [dismissible] false keeps it open on the scrim, drag, Escape and back;
  /// only its actions or close button close it. The sheet stays inside the
  /// top safe area, pads the bottom inset and rises above the keyboard.
  /// Focus moves into the sheet and returns to the opener when it closes.
  /// [useRootNavigator] opens it above the app's navigation bar when the
  /// opener sits in a nested navigator.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissible = true,
    bool useRootNavigator = false,
  }) {
    final opener = context;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: useRootNavigator,
      isDismissible: dismissible,
      enableDrag: dismissible,
      showDragHandle: false,
      // The panel draws its own surface (Sheet and Alert differ).
      backgroundColor: context.dsColors.surface.withValues(alpha: 0),
      elevation: 0,
      constraints: const BoxConstraints(
        maxWidth: DsSize.bottomSheetMaxWidth,
      ),
      sheetAnimationStyle: DsOverlayMotion.style(context),
      builder: (context) => DsOverlayInherit(
        opener: opener,
        child: PopScope(
          canPop: dismissible,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Builder(builder: builder),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final alert = type == DsBottomSheetType.alert;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return DsOverlayClaim(
      child: Material(
        color: alert ? scheme.surfaceContainerLowest : scheme.surface,
        shape: DsShape.shapeExtraLargeTop,
        clipBehavior: Clip.antiAlias,
        child: alert
            ? _AlertBody<T>(sheet: this, bottomInset: bottomInset)
            : _SheetBody<T>(sheet: this, bottomInset: bottomInset),
      ),
    );
  }
}

class _SheetBody<T> extends StatelessWidget {
  const _SheetBody({required this.sheet, required this.bottomInset});

  final DsBottomSheet<T> sheet;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final expanded = sheet.size == DsBottomSheetSize.expanded;
    final title = sheet.title;
    final content = sheet.content;
    final child = sheet.child;
    final primaryAction = sheet.primaryAction;
    final showClose =
        sheet.showClose ?? (sheet.scrollable && primaryAction == null);
    // Medium: the sides are on the header, text and actions, the slot runs
    // edge to edge. Expanded: 16 at the sides of the whole sheet.
    final side = expanded ? DsSpacing.spacing16 : DsSpacing.spacing0;
    final inner = expanded ? DsSpacing.spacing0 : DsSpacing.spacing16;
    final actionSide = expanded ? DsSpacing.spacing8 : DsSpacing.spacing24;
    final bottom = primaryAction != null
        ? DsSpacing.spacing40
        : DsSpacing.spacing24;

    final contentText = content == null
        ? null
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: inner),
            child: Text(
              content,
              style: text.bodyLarge?.copyWith(color: scheme.onSurface),
            ),
          );
    final body = sheet.scrollable
        ? SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing8,
              children: [?contentText, ?child],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing8,
            children: [
              ?contentText,
              if (child != null) Expanded(child: child),
            ],
          );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        DsSpacing.spacing24,
        side,
        bottom + bottomInset,
      ),
      child: Column(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing16,
        children: [
          if (sheet.showHandle) const DsDragHandle(),
          if (title != null || showClose)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: inner),
              child: DsOverlayHeader(
                title: title ?? '',
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
                gap: DsSpacing.spacing8,
                onClose: showClose
                    ? () => DsOverlayRoute.close<T>(context)
                    : null,
              ),
            ),
          if (expanded) Expanded(child: body) else Flexible(child: body),
          if (primaryAction != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: actionSide),
              child: _StackedActions<T>(
                primary: primaryAction,
                secondary: sheet.secondaryAction,
              ),
            ),
        ],
      ),
    );
  }
}

class _AlertBody<T> extends StatelessWidget {
  const _AlertBody({required this.sheet, required this.bottomInset});

  final DsBottomSheet<T> sheet;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final content = sheet.content;
    final child = sheet.child;
    final primaryAction = sheet.primaryAction;
    final showClose = sheet.showClose ?? primaryAction == null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        DsSpacing.spacing24,
        DsSpacing.spacing12,
        DsSpacing.spacing24,
        DsSpacing.spacing40 + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing24,
        children: [
          if (sheet.showHandle) const DsDragHandle(),
          if (showClose)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: DsOverlayCloseButton(
                onPressed: () => DsOverlayRoute.close<T>(context),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpacing.spacing24,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: DsSpacing.spacing8),
                    child: Column(
                      spacing: DsSpacing.spacing16,
                      children: [
                        if (sheet.showIcon)
                          DsOverlayIconBadge(tone: sheet.tone),
                        Semantics(
                          header: true,
                          child: Text(
                            sheet.title ?? '',
                            textAlign: TextAlign.center,
                            style: text.headlineSmall?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        if (content != null)
                          Text(
                            content,
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ?child,
                ],
              ),
            ),
          ),
          if (primaryAction != null)
            _StackedActions<T>(
              primary: primaryAction,
              secondary: sheet.secondaryAction,
            ),
        ],
      ),
    );
  }
}

/// The sheet's `Actions`: Medium buttons over the full width, Primary on
/// top and Secondary below, 8 apart.
class _StackedActions<T> extends StatelessWidget {
  const _StackedActions({required this.primary, this.secondary});

  final DsOverlayAction<T> primary;
  final DsOverlayAction<T>? secondary;

  @override
  Widget build(BuildContext context) {
    final secondary = this.secondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: [
        DsOverlayActionButton<T>(
          action: primary,
          type: DsButtonType.primary,
        ),
        if (secondary != null)
          DsOverlayActionButton<T>(
            action: secondary,
            type: DsButtonType.secondary,
          ),
      ],
    );
  }
}
