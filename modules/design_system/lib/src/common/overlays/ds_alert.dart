import 'package:design_system/src/common/overlays/ds_overlay_action.dart';
import 'package:design_system/src/common/overlays/ds_overlay_tone.dart';
import 'package:design_system/src/mobile/overlays/ds_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The Alert of Global Rules: a confirmation or a result that needs a
/// decision. It opens a `Mobile/BottomSheet` `Type=Alert` with the title,
/// description, tone and actions and completes with the value of the action
/// that closed it (null when dismissed). Irreversible actions pass a
/// destructive `primaryAction`. It opens on the root navigator by default,
/// so the scrim covers the app's navigation bar.
abstract final class DsAlert {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required DsOverlayAction<T> primaryAction,
    String? description,
    DsOverlayAction<T>? secondaryAction,
    DsOverlayTone tone = DsOverlayTone.info,
    bool showIcon = true,
    bool dismissible = true,
    bool useRootNavigator = true,
  }) {
    return DsBottomSheet.show<T>(
      context,
      dismissible: dismissible,
      useRootNavigator: useRootNavigator,
      builder: (context) => DsBottomSheet<T>(
        type: DsBottomSheetType.alert,
        title: title,
        content: description,
        tone: tone,
        showIcon: showIcon,
        primaryAction: primaryAction,
        secondaryAction: secondaryAction,
      ),
    );
  }
}
