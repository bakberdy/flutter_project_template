import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Overlays`: `Mobile/BottomSheet` and
/// `Mobile/PermissionDialog` of page `03 — Base · Mobile`, one use case per
/// Figma variant; each opens from a button in the stage. Sample texts are
/// catalogue content, not app text.
abstract final class MobileOverlaysFolder {
  static const String name = 'Overlays';

  /// Families in catalogue order.
  static const List<String> families = [
    'BottomSheet',
    'PermissionDialog',
  ];

  static const String open = 'Открыть';

  static const String title = 'Управление встречей';

  static const String text =
      'Здесь можно разместить форму, подробности встречи или другую '
      'информацию.';

  static const String alertTitle = 'Удалить встречу?';

  static const String alertText =
      'Участники получат уведомление об отмене. Это действие нельзя отменить.';

  static const String primary = 'Подтвердить';

  static const String secondary = 'Отмена';

  static const String permissionTitle = 'Разрешить Example доступ к камере?';

  static const String permissionText =
      'Камера нужна, чтобы отсканировать QR встречи.';

  static const String allow = 'Разрешить';

  static const String notNow = 'Не сейчас';

  /// Figma `Size` × `Type` × `Tone` of `Mobile/BottomSheet`.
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
