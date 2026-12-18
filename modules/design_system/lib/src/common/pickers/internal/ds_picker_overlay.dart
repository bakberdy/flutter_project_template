import 'package:design_system/src/mobile/overlays/ds_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// How the pickers open: in a bottom sheet without title or close (the
/// picker has its own). The builder builds the unframed panel; its context
/// belongs to the overlay, so `DsOverlayRoute.close` with it closes the
/// overlay.
abstract final class DsPickerOverlay {
  static Future<T?> open<T>(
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
}
