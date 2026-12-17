import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/pending_image.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Overlays`: menu and popover of page
/// `01 — Base · Shared`, the adaptive alert, and the adaptive image viewer
/// (`Mobile/ImageViewer` / `Desktop/ImageViewer`), one use case per Figma
/// variant. Overlays open from a button in the stage. Sample texts are
/// catalogue content, not app text.
abstract final class OverlaysFolder {
  static const String name = 'Overlays';

  /// Families in catalogue order.
  static const List<String> families = [
    'Menu',
    'Popover',
    'Alert',
    'ImageViewer',
  ];

  static const String open = 'Открыть';

  static const String menuTitle = 'Действия';

  static const String title = 'Управление встречей';

  static const String text =
      'Здесь можно разместить форму, подробности встречи или другую '
      'информацию.';

  static const String alertTitle = 'Удалить встречу?';

  static const String alertText =
      'Участники получат уведомление об отмене. Это действие нельзя отменить.';

  static const String destructive = 'Удалить';

  static const String secondary = 'Отмена';

  static const String edit = 'Изменить';

  static const String share = 'Поделиться';

  static const String showArrowKnob = 'Show Arrow';

  /// Sample menu rows: two actions and a separated destructive one.
  static List<DsMenuItem> menuItems({bool selection = false}) => [
    DsMenuItem(
      label: edit,
      icon: DsIcons.pencil,
      selected: selection,
      onSelected: () {},
    ),
    DsMenuItem(
      label: share,
      icon: DsIcons.openInNew,
      onSelected: () {},
    ),
    DsMenuItem(
      label: destructive,
      icon: DsIcons.trash,
      destructive: true,
      separated: true,
      onSelected: () {},
    ),
  ];

  /// Figma `Type` of `Shared/Menu`.
  /// Named `Type …` so the use cases do not repeat the folder name
  /// `Actions` in the navigation tree.
  static const Map<String, DsMenuType> menuVariants = {
    'Type Actions': DsMenuType.actions,
    'Type Selection': DsMenuType.selection,
    'Type Sheet': DsMenuType.sheet,
  };

  /// Figma `Placement` of `Shared/Popover`.
  static const Map<String, DsPopoverPlacement> popoverVariants = {
    'Top': DsPopoverPlacement.top,
    'Bottom': DsPopoverPlacement.bottom,
    'Start': DsPopoverPlacement.start,
    'End': DsPopoverPlacement.end,
  };

  static List<WidgetbookComponent> components() => [
    _menu(),
    _popover(),
    _alert(),
    _imageViewer(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _menu() => WidgetbookComponent(
    name: 'Menu',
    useCases: [
      for (final MapEntry(key: variant, value: type) in menuVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: DsSize.referenceWidthMobile,
            child: type == DsMenuType.sheet
                ? DsMenu(
                    type: type,
                    items: menuItems(),
                  )
                // The desktop menu sits in a popover surface.
                : DsPopover(
                    padded: false,
                    child: DsMenu(
                      type: type,
                      title: menuTitle,
                      items: menuItems(
                        selection: type == DsMenuType.selection,
                      ),
                    ),
                  ),
          ),
        ),
      WidgetbookUseCase(
        name: 'Adaptive',
        builder: (context) => OverlayLauncher(
          label: open,
          onOpen: (anchor) =>
              DsMenu.show(anchor, title: menuTitle, items: menuItems()),
        ),
      ),
    ],
  );

  static WidgetbookComponent _popover() => WidgetbookComponent(
    name: 'Popover',
    useCases: [
      for (final MapEntry(key: variant, value: placement)
          in popoverVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            // Knobs are read while building the use case.
            final showArrow = context.knobs.boolean(
              label: showArrowKnob,
              initialValue: true,
            );
            return OverlayLauncher(
              label: open,
              onOpen: (anchor) => DsPopover.show<void>(
                anchor,
                title: title,
                placement: placement,
                showArrow: showArrow,
                builder: (_) => const Text(text),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _alert() => WidgetbookComponent(
    name: 'Alert',
    useCases: [
      WidgetbookUseCase(
        name: 'Adaptive',
        builder: (context) => OverlayLauncher(
          label: open,
          onOpen: (anchor) => DsAlert.show<bool>(
            anchor,
            title: alertTitle,
            description: alertText,
            tone: DsOverlayTone.error,
            // The catalogue's localizations sit below the root navigator.
            useRootNavigator: false,
            primaryAction: const DsOverlayAction(
              label: destructive,
              value: true,
              destructive: true,
            ),
            secondaryAction: const DsOverlayAction(
              label: secondary,
              value: false,
            ),
          ),
        ),
      ),
    ],
  );

  static const String viewerTitle = 'Фотографии встречи';

  static const String caption = 'Встреча у фонтана, 18:30';

  /// Figma families × `Status` of the image viewer, and whether it has a
  /// title.
  static const Map<String, (DsImageViewerType, String, bool)> viewerVariants = {
    'Mobile Loaded': (DsImageViewerType.mobile, 'loaded', true),
    'Mobile Loading': (DsImageViewerType.mobile, 'loading', true),
    'Mobile Error': (DsImageViewerType.mobile, 'error', true),
    'Mobile No Title': (DsImageViewerType.mobile, 'loaded', false),
    'Desktop Loaded': (DsImageViewerType.desktop, 'loaded', true),
    'Desktop Loading': (DsImageViewerType.desktop, 'loading', true),
    'Desktop Error': (DsImageViewerType.desktop, 'error', true),
  };

  static List<DsGalleryImage> photos(String status) => [
    for (var i = 0; i < 4; i++)
      DsGalleryImage(
        image: switch (status) {
          'loading' => const PendingImage(),
          'error' => DataDisplayKnobs.broken,
          _ => DataDisplayKnobs.photo,
        },
        alt: DataDisplayKnobs.imageAlt,
        caption: i == 0 ? caption : null,
      ),
  ];

  static WidgetbookComponent _imageViewer() => WidgetbookComponent(
    name: 'ImageViewer',
    useCases: [
      for (final MapEntry(key: variant, value: (type, status, titled))
          in viewerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => SizedBox(
            width: type == DsImageViewerType.desktop
                ? DsSize.imageViewerMaxWidth
                : DsSize.referenceWidthMobile,
            height: DsSize.referenceWidthMobile * 2,
            child: DsImageViewer(
              title: titled ? viewerTitle : null,
              type: type,
              images: photos(status),
              errorIllustration: StatusIllustration.serverError,
              onClose: () {},
            ),
          ),
        ),
      WidgetbookUseCase(
        name: 'Adaptive',
        builder: (context) => OverlayLauncher(
          label: open,
          onOpen: (anchor) => DsImageViewer.show(
            anchor,
            title: viewerTitle,
            images: photos('loaded'),
            errorIllustration: StatusIllustration.serverError,
          ),
        ),
      ),
    ],
  );
}
