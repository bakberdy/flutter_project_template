import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Upload`: `Mobile/PhotoUpload` of page
/// `03 — Base · Mobile`, one use case per upload status plus a preview.
/// Sample texts are catalogue content, not app text.
abstract final class MobileUploadFolder {
  static const String name = 'Upload';

  /// Families in catalogue order.
  static const List<String> families = [
    'PhotoUpload',
  ];

  static const String photoLabel = 'Фотография';

  static const String photoHint = 'Добавьте фотографию';

  static const String chooseLabel = 'Выбрать файл';

  static const String requirements = 'JPG, PNG · до 10 МБ';

  static const String filename = 'photo.jpg';

  static const String uploadLabel = 'Загрузить';

  static const String removeLabel = 'Удалить';

  static const String cancelUploadLabel = 'Отменить';

  static const Map<DsPhotoUploadStatus, String> statusTexts = {
    DsPhotoUploadStatus.selected: 'Готово к загрузке',
    DsPhotoUploadStatus.uploading: 'Загружаем фото…',
    DsPhotoUploadStatus.uploaded: 'Фото загружено',
    DsPhotoUploadStatus.error: 'Не удалось загрузить фото.',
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
