import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// What the user chose in the photo action sheet.
enum PhotoAction { library, camera, remove }

/// The action sheet of the avatar: choose from the library, take a photo,
/// and, when there is a photo, remove it. Pops with the chosen [PhotoAction].
abstract final class PhotoActionSheet {
  static Future<PhotoAction?> show(
    BuildContext context, {
    required bool hasPhoto,
  }) {
    final l10n = context.l10n;
    return DsBottomSheet.show<PhotoAction>(
      context,
      useRootNavigator: true,
      builder: (sheetContext) => DsBottomSheet<PhotoAction>(
        title: l10n.photoSheetAvatarTitle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DsListAction(
              title: l10n.photoFromLibrary,
              icon: DsIcons.image,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(PhotoAction.library),
            ),
            DsListAction(
              title: l10n.photoFromCamera,
              icon: DsIcons.camera,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(PhotoAction.camera),
            ),
            if (hasPhoto)
              DsListAction(
                title: l10n.photoRemove,
                icon: DsIcons.trash,
                tone: DsActionTone.destructive,
                onPressed: () =>
                    Navigator.of(sheetContext).pop(PhotoAction.remove),
              ),
          ],
        ),
      ),
    );
  }
}
