import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// What the user chose in the photo action sheet.
enum PhotoAction { change, describe, remove }

/// The action sheet of the avatar or the cover (BRQ-02 S9 step 1): change,
/// describe, remove. Pops with the chosen [PhotoAction].
abstract final class PhotoActionSheet {
  static Future<PhotoAction?> show(BuildContext context, PhotoKind kind) {
    final l10n = context.l10n;
    final avatar = kind == PhotoKind.avatar;
    return DsBottomSheet.show<PhotoAction>(
      context,
      useRootNavigator: true,
      builder: (sheetContext) => DsBottomSheet<PhotoAction>(
        title: avatar ? l10n.photoSheetAvatarTitle : l10n.photoSheetCoverTitle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DsListAction(
              title: avatar ? l10n.photoChange : l10n.coverChange,
              icon: DsIcons.image,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(PhotoAction.change),
            ),
            DsListAction(
              title: avatar ? l10n.photoDescribe : l10n.coverDescribe,
              icon: DsIcons.text,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(PhotoAction.describe),
            ),
            DsListAction(
              title: avatar ? l10n.photoRemove : l10n.coverRemove,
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
