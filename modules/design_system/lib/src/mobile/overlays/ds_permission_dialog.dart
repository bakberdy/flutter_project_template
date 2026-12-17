import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/overlays/ds_overlay_action.dart';
import 'package:design_system/src/common/overlays/internal/ds_dialog_frame.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_action_button.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/PermissionDialog`: asks for a device permission (camera,
/// photos, location) in the centre of the window over a scrim — 320 wide
/// at most, `Surface Container High`, Corner/Extra-large, padding 24, a
/// 40 dp icon, centred title and description, then the Primary "allow"
/// and the Text "not now" buttons over the full width.
///
/// [DsPermissionDialog.show] completes with true (allow), false (not
/// now) or null (scrim, Escape, back; `dismissible` false keeps it open
/// on those).
class DsPermissionDialog extends StatelessWidget {
  const DsPermissionDialog({
    required this.icon,
    required this.title,
    required this.description,
    required this.allowLabel,
    required this.notNowLabel,
    super.key,
  });

  /// Figma `Icon`.
  final DsIcons icon;

  /// Figma `Title`.
  final String title;

  /// Figma `Description`: why the app needs the permission.
  final String description;

  /// Label of the Primary button ("Allow").
  final String allowLabel;

  /// Label of the Text button ("Not now").
  final String notNowLabel;

  /// Opens the dialog; see [DsPermissionDialog].
  static Future<bool?> show(
    BuildContext context, {
    required DsIcons icon,
    required String title,
    required String description,
    required String allowLabel,
    required String notNowLabel,
    bool dismissible = true,
    bool useRootNavigator = true,
  }) {
    final opener = context;
    return showDialog<bool>(
      context: context,
      barrierDismissible: dismissible,
      useRootNavigator: useRootNavigator,
      animationStyle: DsOverlayMotion.style(context),
      builder: (context) => DsOverlayInherit(
        opener: opener,
        child: PopScope(
          canPop: dismissible,
          child: DsDialogFrame(
            minWidth: DsSize.dialogMinWidth,
            maxWidth: DsSize.permissionDialogWidth,
            child: DsPermissionDialog(
              icon: icon,
              title: title,
              description: description,
              allowLabel: allowLabel,
              notNowLabel: notNowLabel,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    return DsOverlayClaim(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Material(
          color: scheme.surfaceContainerHigh,
          shape: DsShape.shapeExtraLarge,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.spacing24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing24,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: DsSpacing.spacing16,
                      children: [
                        DsIcon(
                          icon,
                          size: DsSize.permissionDialogIcon,
                          color: scheme.onSurface,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: DsSpacing.spacing8,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: text.headlineSmall?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              description,
                              textAlign: TextAlign.center,
                              style: text.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: DsSpacing.spacing8,
                  children: [
                    DsOverlayActionButton<bool>(
                      action: DsOverlayAction(
                        label: allowLabel,
                        value: true,
                      ),
                      type: DsButtonType.primary,
                    ),
                    DsOverlayActionButton<bool>(
                      action: DsOverlayAction(
                        label: notNowLabel,
                        value: false,
                      ),
                      type: DsButtonType.text,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
