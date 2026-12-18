import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Upload`: the photo upload, one use case per upload
/// status plus a preview.
/// Sample texts are catalogue content, not app text.
abstract final class MobileUploadFolder {
  static const String name = 'Upload';

  /// Families in catalogue order.
  static const List<String> families = [
    'PhotoUpload',
  ];

  static const String photoLabel = 'Photo';

  static const String photoHint = 'Upload a photo';

  static const String chooseLabel = 'Choose a file';

  static const String requirements = 'JPG, PNG · up to 10 MB';

  static const String filename = 'photo.jpg';

  static const String uploadLabel = 'Upload';

  static const String removeLabel = 'Remove';

  static const String cancelUploadLabel = 'Cancel upload';

  static const Map<DsPhotoUploadStatus, String> statusTexts = {
    DsPhotoUploadStatus.selected: 'Ready to upload',
    DsPhotoUploadStatus.uploading: 'Uploading photo…',
    DsPhotoUploadStatus.uploaded: 'Photo uploaded',
    DsPhotoUploadStatus.error: 'Could not upload the photo.',
  };

  /// The PhotoUpload use case with a preview image.
  static const String previewUseCase = 'Uploaded Preview';

  static List<WidgetbookComponent> components() => [
    _photoUpload(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _photoUpload() => WidgetbookComponent(
    name: 'PhotoUpload',
    useCases: [
      for (final (status, withPreview) in [
        for (final status in DsPhotoUploadStatus.values) (status, false),
        (DsPhotoUploadStatus.uploaded, true),
      ])
        WidgetbookUseCase(
          name: withPreview
              ? previewUseCase
              : '${status.name[0].toUpperCase()}${status.name.substring(1)}',
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsPhotoUpload(
              label: photoLabel,
              hint: photoHint,
              chooseLabel: chooseLabel,
              requirements: requirements,
              status: status,
              preview: withPreview ? DataDisplayKnobs.photo : null,
              filename: filename,
              statusText: statusTexts[status],
              progress: context.knobs.double.slider(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Progress',
                initialValue: 0.5,
              ),
              uploadLabel: uploadLabel,
              removeLabel: removeLabel,
              cancelLabel: cancelUploadLabel,
              onChoose: () {},
              onUpload: () {},
              onRemove: () {},
              onCancel: () {},
              enabled: ActionKnobs.enabled(context),
            ),
          ),
        ),
    ],
  );
}
