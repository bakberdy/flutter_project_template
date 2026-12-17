import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// Which sign-out of `Product/Shared/LogoutOptions` is running.
enum LogoutScope { thisDevice, allDevices }

/// `Product/Shared/LogoutOptions`: the sign-out choices of Profile → «Выйти»
/// (PRD FR-010; BRQ-10 N13 "sign-out elsewhere").
///
/// Content only: the screen puts it into `DsBottomSheet` (title «Выйти
/// из аккаунта?») or `DsDialog`. Column gap 16: two option rows (gap 4;
/// glyph, label, description; at least 56 high) — [thisDeviceLabel]
/// (`Person`) and [allDevicesLabel] (`Close`, in `Error`: it signs out
/// everywhere) — then the full-width `Button/Secondary` [cancelLabel].
/// The consequences are in the descriptions; every text is the screen's.
/// [signingOut] shows the tapped option loading and disables the other
/// option and Cancel until the screen closes the sheet.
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
    this.signingOut,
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

  /// The sign-out in progress, or null.
  final LogoutScope? signingOut;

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
                loading: signingOut == LogoutScope.thisDevice,
                enabled: signingOut != LogoutScope.allDevices,
                onTap: onThisDevice,
              ),
              DsSettingsRow(
                title: allDevicesLabel,
                description: allDevicesDescription,
                leadingIcon: DsIcons.close,
                accessory: DsSettingsAccessory.none,
                tone: DsActionTone.destructive,
                loading: signingOut == LogoutScope.allDevices,
                enabled: signingOut != LogoutScope.thisDevice,
                onTap: onAllDevices,
              ),
            ],
          ),
          DsButton(
            label: cancelLabel,
            onPressed: signingOut == null ? onCancel : null,
            type: DsButtonType.secondary,
          ),
        ],
      ),
    );
  }
}
