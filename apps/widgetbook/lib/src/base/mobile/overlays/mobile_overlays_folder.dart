import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Overlays`: the bottom sheet and the permission dialog,
/// one use case per variant; each opens from a button in the stage. Sample
/// texts are catalogue content, not app text.
abstract final class MobileOverlaysFolder {
  static const String name = 'Overlays';

  /// Families in catalogue order.
  static const List<String> families = [
    'BottomSheet',
    'PermissionDialog',
  ];

  static const String open = 'Open';

  static const String title = 'Manage item';

  static const String text =
      'A form, details or any other content can go here.';

  static const String alertTitle = 'Delete this item?';

  static const String alertText =
      'The item and its data are removed. This cannot be undone.';

  static const String primary = 'Confirm';

  static const String secondary = 'Cancel';

  static const String permissionTitle = 'Allow camera access?';

  static const String permissionText =
      'The camera is needed to scan a QR code.';

  static const String allow = 'Allow';

  static const String notNow = 'Not now';

  /// The bottom sheet's size × type × tone.
  static const Map<
    String,
    (DsBottomSheetSize, DsBottomSheetType, DsOverlayTone)
  >
  bottomSheetVariants = {
    'Medium Sheet': (
      DsBottomSheetSize.medium,
      DsBottomSheetType.sheet,
      DsOverlayTone.info,
    ),
    'Expanded Sheet': (
      DsBottomSheetSize.expanded,
      DsBottomSheetType.sheet,
      DsOverlayTone.info,
    ),
    'Alert Info': (
      DsBottomSheetSize.medium,
      DsBottomSheetType.alert,
      DsOverlayTone.info,
    ),
    'Alert Success': (
      DsBottomSheetSize.medium,
      DsBottomSheetType.alert,
      DsOverlayTone.success,
    ),
    'Alert Warning': (
      DsBottomSheetSize.medium,
      DsBottomSheetType.alert,
      DsOverlayTone.warning,
    ),
    'Alert Error': (
      DsBottomSheetSize.medium,
      DsBottomSheetType.alert,
      DsOverlayTone.error,
    ),
  };

  static List<WidgetbookComponent> components() => [
    _bottomSheet(),
    _permissionDialog(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _bottomSheet() => WidgetbookComponent(
    name: 'BottomSheet',
    useCases: [
      for (final MapEntry(key: variant, value: (size, type, tone))
          in bottomSheetVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => OverlayLauncher(
            label: open,
            onOpen: (anchor) => DsBottomSheet.show<bool>(
              anchor,
              builder: (_) => DsBottomSheet<bool>(
                size: size,
                type: type,
                tone: tone,
                title: type == DsBottomSheetType.alert ? alertTitle : title,
                content: type == DsBottomSheetType.alert ? alertText : text,
                primaryAction: const DsOverlayAction(
                  label: primary,
                  value: true,
                ),
                secondaryAction: const DsOverlayAction(
                  label: secondary,
                  value: false,
                ),
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _permissionDialog() => WidgetbookComponent(
    name: 'PermissionDialog',
    useCases: [
      WidgetbookUseCase(
        name: 'PermissionDialog',
        builder: (context) => OverlayLauncher(
          label: open,
          onOpen: (anchor) => DsPermissionDialog.show(
            anchor,
            icon: DsIcons.camera,
            title: permissionTitle,
            description: permissionText,
            allowLabel: allow,
            notNowLabel: notNow,
          ),
        ),
      ),
    ],
  );
}
