import 'package:design_system/src/common/overlays/ds_overlay_action.dart';
import 'package:design_system/src/common/overlays/ds_overlay_tone.dart';
import 'package:design_system/src/desktop/overlays/ds_dialog.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/mobile/overlays/ds_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The adaptive Alert of Global Rules: a confirmation or a result that
/// needs a decision. Below 840 dp window width it opens a
/// `Mobile/BottomSheet` `Type=Alert`, from 840 a `Desktop/Dialog`
/// `Type=Alert`; both show the same title, description, tone and actions
/// and complete with the value of the action that closed them (null when
/// dismissed). Irreversible actions pass a destructive `primaryAction`.
/// Both open on the root navigator by default, so the scrim covers the
/// app's navigation bar.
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
    if (MediaQuery.sizeOf(context).width < DsSize.breakpointExpanded) {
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
    return DsDialog.show<T>(
      context,
      dismissible: dismissible,
      useRootNavigator: useRootNavigator,
      maxWidth: DsSize.dialogAlertMaxWidth,
      builder: (context) => DsDialog<T>(
        type: DsDialogType.alert,
        title: title,
        description: description,
        tone: tone,
        showIcon: showIcon,
        primaryAction: primaryAction,
        secondaryAction: secondaryAction,
      ),
    );
  }
}
