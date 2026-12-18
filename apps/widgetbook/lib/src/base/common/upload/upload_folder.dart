import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Upload`: the attachment card, one use case per type
/// (file, image) and status (ready, uploading, error). Sample texts are
/// catalogue content, not app text.
abstract final class UploadFolder {
  static const String name = 'Upload';

  /// Families in catalogue order.
  static const List<String> families = ['AttachmentCard'];

  static const String fileName = 'Invoice_2026.pdf';

  static const String imageName = 'Sample_photo.jpg';

  static const String size = '1.8 MB';

  static const String uploadingText = 'Uploading…';

  static const String errorMessage = 'Could not upload the attachment';

  static const String retryLabel = 'Retry';

  static const String removeLabel = 'Remove attachment';

  /// Type and status variants, by use case name.
  static const Map<String, (DsAttachmentType, DsAttachmentStatus)>
  attachmentVariants = {
    'File Ready': (DsAttachmentType.file, DsAttachmentStatus.ready),
    'File Uploading': (
      DsAttachmentType.file,
      DsAttachmentStatus.uploading,
    ),
    'File Error': (DsAttachmentType.file, DsAttachmentStatus.error),
    'Image Ready': (DsAttachmentType.image, DsAttachmentStatus.ready),
    'Image Uploading': (
      DsAttachmentType.image,
      DsAttachmentStatus.uploading,
    ),
    'Image Error': (DsAttachmentType.image, DsAttachmentStatus.error),
  };

  static List<WidgetbookComponent> components() => [_attachmentCard()];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _attachmentCard() => WidgetbookComponent(
    name: 'AttachmentCard',
    useCases: [
      for (final MapEntry(key: variant, value: (type, status))
          in attachmentVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final image = type == DsAttachmentType.image;
            final uploading = status == DsAttachmentStatus.uploading;
            return ActionStage(
              width: ActionKnobs.width(context),
              child: DsAttachmentCard(
                name: image ? imageName : fileName,
                details: uploading ? uploadingText : size,
                removeLabel: removeLabel,
                type: type,
                status: status,
                cover: image
                    ? Image(
                        image: DataDisplayKnobs.photo,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      )
                    : null,
                progress: uploading
                    ? context.knobs.double.slider(
                        // Widgetbook knob name. hardcoded-ui-text: allow
                        label: 'Progress',
                        initialValue: 0.5,
                      )
                    : null,
                progressLabel: uploading ? '50%' : null,
                errorMessage: errorMessage,
                retryLabel: retryLabel,
                onRemove: ActionKnobs.enabled(context) ? () {} : null,
                onRetry: ActionKnobs.enabled(context) ? () {} : null,
              ),
            );
          },
        ),
    ],
  );
}
