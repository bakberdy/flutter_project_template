import 'package:design_system/src/common/upload/ds_photo_upload_status.dart';
import 'package:design_system/src/common/upload/internal/ds_photo_upload_body.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Desktop/PhotoUpload` of page `02 — Base · Desktop`: one photo field
/// with its upload states, the desktop width of `Mobile/PhotoUpload`.
///
/// Same anatomy as `DsPhotoUpload`: padding 16, gap 12, Corner/Large on
/// `Surface Container Low`; the [label], a 184 high preview, then per
/// [status] the empty prompt with the [chooseLabel] button, or the photo
/// with [filename], [statusText] and [requirements] and the Upload /
/// Remove / Cancel buttons. On Error the upload button retries: pass the
/// retry text as [uploadLabel]. Fills its parent's width (560 inside an
/// unbounded row).
///
/// The design system never picks, drops or uploads files: the screen opens
/// its picker in [onChoose], owns any drop region around the field (a
/// desktop or web drop plugin in the app) and sets [dragOver] while a drag
/// hovers it (the preview is then outlined 2 dp `Primary`), and reports
/// the state back through [status], [preview], [filename], [statusText] and
/// [progress]. A button shows when its label is given; a null callback
/// disables it. With [enabled] false the fills and texts are drawn at 38 %
/// and the buttons take their own disabled style.
class DsDesktopPhotoUpload extends StatelessWidget {
  const DsDesktopPhotoUpload({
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
    this.dragOver = false,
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

  /// Upload button (Selected) or retry button (Error).
  final String? uploadLabel;
  final String? removeLabel;
  final String? cancelLabel;

  final VoidCallback? onChoose;
  final VoidCallback? onUpload;
  final VoidCallback? onRemove;
  final VoidCallback? onCancel;

  /// A drag with a file hovers the field (set by the screen's drop
  /// region).
  final bool dragOver;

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
    dragOver: dragOver,
    defaultWidth: DsSize.desktopPhotoUploadDefaultWidth,
  );
}
