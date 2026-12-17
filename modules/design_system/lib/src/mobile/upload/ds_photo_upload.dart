import 'package:design_system/src/common/upload/ds_photo_upload_status.dart';
import 'package:design_system/src/common/upload/internal/ds_photo_upload_body.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/PhotoUpload` of page `03 — Base · Mobile`: one photo field with
/// its upload states.
///
/// Fills its parent's width (408 inside an unbounded row) and hugs its
/// height: padding 16, gap 12, Corner/Large on `Surface Container Low`;
/// the [label] (`title/medium`), a 184 high Corner/Medium preview on
/// `Surface Container Highest`, then per [status]:
/// - Empty: the preview holds the `Add` icon, the [hint] and an Outlined
///   [chooseLabel] button calling [onChoose]; [requirements] below.
/// - Other statuses: the [preview] image covers the box (the `Image` icon
///   while it is null or fails), then [filename], [statusText] (`Error`
///   on error) and [requirements]; Selected and Error add a Primary
///   [uploadLabel] button ([onUpload]) and a Text [removeLabel] button
///   ([onRemove]); Uploading a linear progress ([progress], null is
///   indeterminate) and a Text [cancelLabel] button ([onCancel]);
///   Uploaded the Remove button.
///
/// The design system never picks or uploads files: the screen opens its
/// picker in [onChoose] and reports the state back through [status],
/// [preview], [filename], [statusText] and [progress]. A button shows when
/// its label is given; a null callback disables it. With [enabled] false
/// (Figma `Availability=Disabled`) the fills and texts are drawn at 38 %
/// and every button takes its own disabled style (not dimmed twice). The
/// status line is the one live announcement (the progress is named by
/// [label]); the preview image is named by [previewLabel].
class DsPhotoUpload extends StatelessWidget {
  const DsPhotoUpload({
    required this.label,
    required this.hint,
    required this.chooseLabel,
    required this.requirements,
    this.status = DsPhotoUploadStatus.empty,
    this.preview,
    this.previewLabel,
    this.filename,
    this.statusText,
    this.progress,
    this.uploadLabel,
    this.removeLabel,
    this.cancelLabel,
    this.onChoose,
    this.onUpload,
    this.onRemove,
    this.onCancel,
    this.enabled = true,
    super.key,
  }) : assert(
         progress == null || (progress >= 0 && progress <= 1),
         'progress runs from 0 to 1',
       );

  /// Figma `Label`.
  final String label;

  /// Figma `Title`: the prompt inside the empty preview.
  final String hint;

  /// Label of the choose button of the empty preview.
  final String chooseLabel;

  /// Figma `Requirements`, for example «JPG, PNG · до 10 МБ».
  final String requirements;

  /// Figma `Status`.
  final DsPhotoUploadStatus status;

  /// The chosen or uploaded photo; the caller picks the provider.
  final ImageProvider? preview;

  /// Accessible name of the [preview] image; defaults to [filename], then
  /// [label].
  final String? previewLabel;

  /// Figma `Filename`.
  final String? filename;

  /// Figma `Selected Text`, `Uploading Text`, `Uploaded Text` or
  /// `Error Message`: the line for the current [status].
  final String? statusText;

  /// Upload progress from 0 to 1 while uploading; null is indeterminate.
  final double? progress;

  final String? uploadLabel;
  final String? removeLabel;
  final String? cancelLabel;

  final VoidCallback? onChoose;
  final VoidCallback? onUpload;
  final VoidCallback? onRemove;
  final VoidCallback? onCancel;

  /// False is Figma `Availability=Disabled`.
  final bool enabled;

  @override
  Widget build(BuildContext context) => DsPhotoUploadBody(
    label: label,
    hint: hint,
    chooseLabel: chooseLabel,
    requirements: requirements,
    status: status,
    preview: preview,
    previewLabel: previewLabel,
    filename: filename,
    statusText: statusText,
    progress: progress,
    uploadLabel: uploadLabel,
    removeLabel: removeLabel,
    cancelLabel: cancelLabel,
    onChoose: onChoose,
    onUpload: onUpload,
    onRemove: onRemove,
    onCancel: onCancel,
    enabled: enabled,
    defaultWidth: DsSize.scaffoldDefaultWidth,
  );
}
