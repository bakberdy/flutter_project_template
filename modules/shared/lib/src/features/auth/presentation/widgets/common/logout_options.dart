import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// The sign-out choices of the Profile tab.
///
/// Content only: the screen puts it into `DsBottomSheet` (title «Выйти
/// из аккаунта?») or `DsDialog`. Column gap 16: two option rows (gap 4;
/// glyph, label, description; at least 56 high) — [thisDeviceLabel]
/// (`Person`) and [allDevicesLabel] (`Close`, in `Error`: it signs out
/// everywhere) — then the full-width `Button/Secondary` [cancelLabel].
/// The consequences are in the descriptions; every text is the screen's.
/// Each option and Cancel render their own `ButtonStatus` from the
/// screen's Bloc: [thisDeviceButton], [allDevicesButton], [cancelButton].
/// Without a width bound it takes the Figma 408.
class LogoutOptions extends StatelessWidget {
  const LogoutOptions({
    required this.thisDeviceLabel,
    required this.onThisDevice,
    required this.allDevicesLabel,
    required this.onAllDevices,
    required this.cancelLabel,
    required this.onCancel,
    this.thisDeviceDescription,
    this.allDevicesDescription,
    this.thisDeviceButton = ButtonStatus.enabled,
    this.allDevicesButton = ButtonStatus.enabled,
    this.cancelButton = ButtonStatus.enabled,
    super.key,
  });

  /// «Только на этом устройстве».
  final String thisDeviceLabel;

  /// «На других устройствах вход сохранится».
  final String? thisDeviceDescription;
  final VoidCallback onThisDevice;

  /// «На всех устройствах».
  final String allDevicesLabel;

  /// «Понадобится войти заново везде».
  final String? allDevicesDescription;
  final VoidCallback onAllDevices;

  /// «Отмена».
  final String cancelLabel;
  final VoidCallback onCancel;

  /// The state of the «this device» option.
  final ButtonStatus thisDeviceButton;

  /// The state of the «all devices» option.
  final ButtonStatus allDevicesButton;

  /// The state of Cancel.
  final ButtonStatus cancelButton;

  @override
  Widget build(BuildContext context) {
    return ProductFallbackWidth(
      width: DsSize.productListWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing16,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing4,
            children: [
              DsSettingsRow(
                title: thisDeviceLabel,
                description: thisDeviceDescription,
                leadingIcon: DsIcons.person,
                accessory: DsSettingsAccessory.none,
                loading: thisDeviceButton.isLoading,
                enabled: thisDeviceButton != ButtonStatus.disabled,
                onTap: onThisDevice,
              ),
              DsSettingsRow(
                title: allDevicesLabel,
                description: allDevicesDescription,
                leadingIcon: DsIcons.close,
                accessory: DsSettingsAccessory.none,
                tone: DsActionTone.destructive,
                loading: allDevicesButton.isLoading,
                enabled: allDevicesButton != ButtonStatus.disabled,
                onTap: onAllDevices,
              ),
            ],
          ),
          DsButton(
            label: cancelLabel,
            loading: cancelButton.isLoading,
            onPressed: cancelButton.isEnabled ? onCancel : null,
            type: DsButtonType.secondary,
          ),
        ],
      ),
    );
  }
}
