import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/pending_image.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Overlays`: the menu, the alert and the image viewer, one
/// use case per variant. Overlays open from a button in the stage. Sample
/// texts are catalogue content, not app text.
abstract final class OverlaysFolder {
  static const String name = 'Overlays';

  /// Families in catalogue order.
  static const List<String> families = ['Menu', 'Alert', 'ImageViewer'];

  static const String open = 'Open';

  static const String menuTitle = 'Actions';

  static const String title = 'Manage item';

  static const String text =
      'A form, details or any other content can go here.';

  static const String alertTitle = 'Delete this item?';

  static const String alertText =
      'The item and its data are removed. This cannot be undone.';

  static const String destructive = 'Delete';

  static const String secondary = 'Cancel';

  static const String edit = 'Edit';

  static const String share = 'Share';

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

  static List<WidgetbookComponent> components() => [
    _menu(),
    _alert(),
    _imageViewer(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _menu() => WidgetbookComponent(
    name: 'Menu',
    useCases: [
      WidgetbookUseCase(
        name: 'Actions',
        builder: (context) => ActionStage(
          width: DsSize.referenceWidthMobile,
          child: DsMenu(title: menuTitle, items: menuItems()),
        ),
      ),
      WidgetbookUseCase(
        name: 'Choices',
        builder: (context) => ActionStage(
          width: DsSize.referenceWidthMobile,
          child: DsMenu(
            title: menuTitle,
            selection: true,
            items: menuItems(selection: true),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'In a sheet',
        builder: (context) => OverlayLauncher(
          label: open,
          onOpen: (anchor) => DsMenu.show(
            anchor,
            title: menuTitle,
            items: menuItems(),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _alert() => WidgetbookComponent(
    name: 'Alert',
    useCases: [
      WidgetbookUseCase(
        name: 'Alert',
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

  static const String viewerTitle = 'Photos';

  static const String caption = 'A photo with a caption';

  /// The viewer's `Status` and whether it has a title.
  static const Map<String, (String, bool)> viewerVariants = {
    'Loaded': ('loaded', true),
    'Loading': ('loading', true),
    'Error': ('error', true),
    'No Title': ('loaded', false),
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
      for (final MapEntry(key: variant, value: (status, titled))
          in viewerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: DsSize.referenceWidthMobile,
            child: SizedBox(
              width: double.infinity,
              height: DsSize.referenceWidthMobile * 2,
              child: DsImageViewer(
                title: titled ? viewerTitle : null,
                images: photos(status),
                errorIllustration: StatusIllustration.serverError,
                onClose: () {},
              ),
            ),
          ),
        ),
      WidgetbookUseCase(
        name: 'Opened from a button',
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
