import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Desktop / Overlays`: `Desktop/Dialog`, `Desktop/Drawer` and
/// `Desktop/Tooltip` of page `02 — Base · Desktop`, one use case per Figma
/// variant; dialog and drawer open from a button in the stage. Sample texts
/// are catalogue content, not app text.
abstract final class DesktopOverlaysFolder {
  static const String name = 'Overlays';

  /// Families in catalogue order.
  static const List<String> families = [
    'Dialog',
    'Drawer',
    'Tooltip',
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

  static const String destructive = 'Удалить';

  static const String secondary = 'Отмена';

  static const String tooltip = 'Настройки профиля';

  static const String textKnob = 'Text';

  /// Figma `Type` × `Tone` × `Length` of `Desktop/Dialog`; the destructive
  /// Standard dialog is a destructive primary action.
  static const Map<String, (DsDialogType, DsOverlayTone, DsDialogLength, bool)>
  dialogVariants = {
    'Standard': (
      DsDialogType.standard,
      DsOverlayTone.info,
      DsDialogLength.short,
      false,
    ),
    'Standard Destructive': (
      DsDialogType.standard,
      DsOverlayTone.info,
      DsDialogLength.short,
      true,
    ),
    'Standard Long': (
      DsDialogType.standard,
      DsOverlayTone.info,
      DsDialogLength.long,
      false,
    ),
    'Alert Info': (
      DsDialogType.alert,
      DsOverlayTone.info,
      DsDialogLength.short,
      false,
    ),
    'Alert Success': (
      DsDialogType.alert,
      DsOverlayTone.success,
      DsDialogLength.short,
      false,
    ),
    'Alert Warning': (
      DsDialogType.alert,
      DsOverlayTone.warning,
      DsDialogLength.short,
      false,
    ),
    'Alert Error': (
      DsDialogType.alert,
      DsOverlayTone.error,
      DsDialogLength.short,
      true,
    ),
  };

  /// Figma `Status` of `Desktop/Drawer` (Error is a StateView in the
  /// content).
  static const Map<String, bool> drawerVariants = {
    'Loaded': false,
    'Loading': true,
  };

  static List<WidgetbookComponent> components() => [
    _dialog(),
    _drawer(),
    _tooltip(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _tooltip() => WidgetbookComponent(
    name: 'Tooltip',
    useCases: [
      WidgetbookUseCase(
        name: 'Tooltip',
        builder: (context) => ActionStage(
          width: DsSize.referenceWidthMobile,
          child: DsTooltip(
            message: context.knobs.string(
              label: textKnob,
              initialValue: tooltip,
            ),
            child: DsIconButton(
              icon: DsIcons.settings,
              semanticLabel: tooltip,
              type: DsButtonType.text,
              onPressed: () {},
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _dialog() => WidgetbookComponent(
    name: 'Dialog',
    useCases: [
      for (final MapEntry(
            key: variant,
            value: (type, tone, length, isDestructive),
          )
          in dialogVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => OverlayLauncher(
            label: open,
            onOpen: (anchor) => DsDialog.show<bool>(
              anchor,
              maxWidth: type == DsDialogType.alert
                  ? DsSize.dialogAlertMaxWidth
                  : DsSize.dialogMaxWidth,
              builder: (_) => DsDialog<bool>(
                type: type,
                tone: tone,
                length: length,
                title: type == DsDialogType.alert ? alertTitle : title,
                description: type == DsDialogType.alert ? alertText : null,
                primaryAction: DsOverlayAction(
                  label: isDestructive ? destructive : primary,
                  value: true,
                  destructive: isDestructive,
                ),
                secondaryAction: const DsOverlayAction(
                  label: secondary,
                  value: false,
                ),
                child: type == DsDialogType.alert
                    ? null
                    : Text(
                        length == DsDialogLength.long ? text * 30 : text,
                      ),
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _drawer() => WidgetbookComponent(
    name: 'Drawer',
    useCases: [
      for (final MapEntry(key: variant, value: loading)
          in drawerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => OverlayLauncher(
            label: open,
            onOpen: (anchor) => DsDrawer.show<bool>(
              anchor,
              builder: (_) => DsDrawer<bool>(
                title: title,
                loading: loading,
                primaryAction: const DsOverlayAction(
                  label: primary,
                  value: true,
                ),
                secondaryAction: const DsOverlayAction(
                  label: secondary,
                  value: false,
                ),
                child: const Text(text),
              ),
            ),
          ),
        ),
    ],
  );
}
