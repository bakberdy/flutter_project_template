import 'package:design_system/src/common/overlays/ds_popover.dart';
import 'package:design_system/src/common/overlays/ds_popover_placement.dart';
import 'package:design_system/src/desktop/overlays/ds_dialog.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/mobile/overlays/ds_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// How the pickers open (Figma: Mobile in a BottomSheet, Desktop in a
/// Popover or Dialog): below 840 dp window width in a bottom sheet without
/// title or close (the picker has its own), from 840 in a popover beside
/// the opener or in a dialog. The builder builds the unframed panel; its
/// context belongs to the overlay, so `DsOverlayRoute.close` with it
/// closes the overlay.
abstract final class DsPickerOverlay {
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= DsSize.breakpointExpanded;

  /// Opens [builder] in the overlay of the window width of [context]: a
  /// bottom sheet when narrow; when wide a dialog if [dialogMaxWidth] is
  /// given, otherwise a popover [popoverWidth] wide. The builder can tell
  /// which with [isWide] on its own context.
  static Future<T?> open<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    required bool useRootNavigator,
    double popoverWidth = DsSize.datePickerWidth,
    DsPopoverPlacement placement = DsPopoverPlacement.bottom,
    double? dialogMaxWidth,
  }) {
    if (!isWide(context)) {
      return sheet<T>(
        context,
        builder: builder,
        useRootNavigator: useRootNavigator,
      );
    }
    if (dialogMaxWidth != null) {
      return dialog<T>(context, builder: builder, maxWidth: dialogMaxWidth);
    }
    return popover<T>(
      context,
      builder: builder,
      width: popoverWidth,
      placement: placement,
    );
  }

  static Future<T?> sheet<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    required bool useRootNavigator,
  }) => DsBottomSheet.show<T>(
    context,
    useRootNavigator: useRootNavigator,
    builder: (_) => DsBottomSheet<T>(
      showClose: false,
      child: Builder(builder: builder),
    ),
  );

  /// A popover [width] wide beside the widget of [anchorContext], with no
  /// pointer and no padding of its own.
  static Future<T?> popover<T>(
    BuildContext anchorContext, {
    required WidgetBuilder builder,
    required double width,
    required DsPopoverPlacement placement,
  }) => DsPopover.show<T>(
    anchorContext,
    padded: false,
    showArrow: false,
    placement: placement,
    builder: (context) => SizedBox(width: width, child: builder(context)),
  );

  /// A dialog at most [maxWidth] wide whose [builder] draws its own
  /// surface.
  static Future<T?> dialog<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    required double maxWidth,
  }) => DsDialog.show<T>(context, maxWidth: maxWidth, builder: builder);
}
