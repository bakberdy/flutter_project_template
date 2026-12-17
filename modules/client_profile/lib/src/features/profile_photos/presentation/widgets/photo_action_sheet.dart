import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// What the user chose in the photo action sheet.
enum PhotoAction { change, describe, remove }

/// The action sheet of the avatar: change, describe, remove. Pops with the
/// chosen [PhotoAction].
abstract final class PhotoActionSheet {
  static Future<PhotoAction?> show(BuildContext context) {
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
              title: l10n.photoChange,
              icon: DsIcons.image,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(PhotoAction.change),
            ),
            DsListAction(
              title: l10n.photoDescribe,
              icon: DsIcons.text,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(PhotoAction.describe),
            ),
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
