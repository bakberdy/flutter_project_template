import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/feedback/ds_progress.dart';
import 'package:design_system/src/desktop/internal/ds_interaction_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Status` of `Desktop/FileUpload`.
enum DsFileUploadStatus {
  /// Nothing chosen: the prompt and the choose button.
  idle,

  /// Uploading: progress and its label.
  uploading,

  /// Uploaded: the file details and the replace button.
  uploaded,

  /// The upload failed: the error message and the retry button.
  error,
}

/// `Desktop/FileUpload` of page `02 — Base · Desktop`: a drop zone for one
/// file with its upload states.
///
/// Fills its parent's width (358 inside an unbounded row) and hugs its
/// height: padding 24, gap 12, Corner/Medium on `Surface` with a 1 dp
/// `Outline Variant` border (`Error` on error, 2 dp `Primary` while
/// [dragOver]). Children: a 24 dp status icon (`Image`; `Check` uploaded;
/// `Error` on error), the [title] (`title/medium`; [uploadedTitle] once
/// uploaded), one line in `body/medium` — the [description] prompt while
/// idle, otherwise the [fileDetails] — and the [hint] (`body/small`
/// `On Surface Variant`). Then per [status]:
/// - Idle: an Outlined [chooseLabel] button. The whole card is the button:
///   a tap, Enter or Space calls [onChoose]; hover and press lay
///   `On Surface` at 8 % / 10 % over it, keyboard focus draws the 2 dp
///   `Primary` ring (Figma `Interaction`).
/// - Uploading: a 4 dp linear progress ([progress], null is
///   indeterminate; its value carries the percent) and the
///   [progressLabel] (`body/small`; not a live region, so screen readers
///   are not interrupted on every tick). No button: Figma's Uploading
///   variant has none, so a FileUpload cannot be cancelled from the field
///   (unlike PhotoUpload).
/// - Uploaded: an Outlined [replaceLabel] button calling [onChoose]; the
///   title switches to [uploadedTitle] and is announced (live region).
/// - Error: the [errorText] (`body/small` `Error`, live region) and an
///   Outlined [retryLabel] button calling [onRetry].
/// Uploaded and Error add a Text [removeLabel] button ([onRemove]) when it
/// is given. A button shows when its label is given.
///
/// The design system never picks, drops or uploads files: the screen
/// opens its picker in [onChoose], owns any drop region around the field
/// (a desktop or web drop plugin in the app) and sets [dragOver] while a
/// drag hovers it, and reports the state back through [status],
/// [fileDetails], [progress] and the texts. With [enabled] false (Figma
/// `Availability=Disabled`) fills and texts are drawn at 38 %, buttons take
/// their own disabled style and nothing reacts.
class DsFileUpload extends StatelessWidget {
  const DsFileUpload({
    required this.title,
    required this.description,
    required this.hint,
    required this.chooseLabel,
    this.status = DsFileUploadStatus.idle,
    this.uploadedTitle,
    this.fileDetails,
    this.progress,
    this.progressLabel,
    this.errorText,
    this.replaceLabel,
    this.retryLabel,
    this.removeLabel,
    this.onChoose,
    this.onRetry,
    this.onRemove,
    this.dragOver = false,
    this.enabled = true,
    super.key,
  }) : assert(
         progress == null || (progress >= 0 && progress <= 1),
         'progress runs from 0 to 1',
       );

  /// Figma `Title`, for example «Добавьте файл».
  final String title;

  /// The idle prompt, for example «Выберите файл или перетащите его сюда.».
  final String description;

  /// Figma `Hint`, for example «PDF, PNG, JPG · до 10 МБ».
  final String hint;

  /// Label of the idle choose button.
  final String chooseLabel;

  /// Figma `Status`.
  final DsFileUploadStatus status;

  /// Figma `Uploaded Title`; the [title] stays when null.
  final String? uploadedTitle;

  /// Figma `File Details`, for example «document.pdf · 2.4 МБ».
  final String? fileDetails;

  /// Upload progress from 0 to 1 while uploading; null is indeterminate.
  final double? progress;

  /// Figma `Progress Label`, for example «Загрузка · 60%».
  final String? progressLabel;

  /// Figma `Error Message`.
  final String? errorText;

  /// Label of the replace button once uploaded.
  final String? replaceLabel;

  /// Label of the retry button on error.
  final String? retryLabel;

  /// Label of the optional remove button (uploaded and error).
  final String? removeLabel;

  /// Choose (idle) or replace (uploaded) the file.
  final VoidCallback? onChoose;
  final VoidCallback? onRetry;
  final VoidCallback? onRemove;

  /// A drag with a file hovers the idle field (Figma `Interaction=Drag
  /// Over`), set by the screen's drop region. Ignored outside Idle and
  /// while disabled: Figma has Drag Over only on the idle field (for a drop
  /// on an uploaded or failed field the screen sets the status back to
  /// idle first).
  final bool dragOver;

  /// False is Figma `Availability=Disabled`.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final idle = status == DsFileUploadStatus.idle;
    final onChoose = enabled ? this.onChoose : null;
    final card = DsInteractionFrame(
      enabled: enabled,
      onTap: idle ? onChoose : null,
      builder: (context, states) => _Card(
        upload: this,
        states: states,
        dragOver: idle && enabled && dragOver,
      ),
    );
    return DsFiniteWidth(
      fallback: DsSize.fileUploadDefaultWidth,
      child: idle
          ? MergeSemantics(
              child: Semantics(
                button: true,
                enabled: enabled && onChoose != null,
                child: card,
              ),
            )
          : card,
    );
  }
}

/// The card of [upload] in the given interaction [states].
class _Card extends StatelessWidget {
  const _Card({
    required this.upload,
    required this.states,
    required this.dragOver,
  });

  final DsFileUpload upload;
  final Set<WidgetState> states;
  final bool dragOver;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final text = context.dsText;
    final upload = this.upload;
    final status = upload.status;
    final enabled = upload.enabled;
    final fade = enabled ? DsState.opaque : DsState.disabledContent;
    VoidCallback? live(VoidCallback? callback) => enabled ? callback : null;
    final error = status == DsFileUploadStatus.error;
    final uploaded = status == DsFileUploadStatus.uploaded;
    final idle = status == DsFileUploadStatus.idle;

    final border = dragOver
        ? context.dsElevations.focusIndicator.copyWith(color: colors.primary)
        : BorderSide(color: error ? colors.error : colors.outlineVariant);
    final layer = states.contains(WidgetState.pressed)
        ? DsState.pressed
        : states.contains(WidgetState.hovered)
        ? DsState.hover
        : null;
    final focused = states.contains(WidgetState.focused);

    final line = idle ? upload.description : upload.fileDetails;
    final progressLabel = upload.progressLabel;
    final errorText = upload.errorText;
    final buttonLabel = switch (status) {
      DsFileUploadStatus.idle => upload.chooseLabel,
      DsFileUploadStatus.uploaded => upload.replaceLabel,
      DsFileUploadStatus.error => upload.retryLabel,
      DsFileUploadStatus.uploading => null,
    };
    final removeLabel = (uploaded || error) ? upload.removeLabel : null;

    final mainButton = buttonLabel == null
        ? null
        : DsButton(
            label: buttonLabel,
            type: DsButtonType.outlined,
            expand: false,
            onPressed: live(error ? upload.onRetry : upload.onChoose),
          );

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        color: layer == null ? null : colors.onSurface.withValues(alpha: layer),
        shape: DsShape.shapeMedium.copyWith(
          side: focused
              ? context.dsElevations.focusIndicator.copyWith(
                  color: colors.primary,
                )
              : BorderSide.none,
        ),
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.surface.withValues(alpha: colors.surface.a * fade),
          shape: DsShape.shapeMedium.copyWith(
            side: border.copyWith(
              color: border.color.withValues(
                alpha: border.color.a * fade,
              ),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing12,
            children: [
              Opacity(
                opacity: fade,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DsIcon(
                    switch (status) {
                      DsFileUploadStatus.uploaded => DsIcons.check,
                      DsFileUploadStatus.error => DsIcons.error,
                      _ => DsIcons.image,
                    },
                    color: error ? colors.error : colors.onSurfaceVariant,
                  ),
                ),
              ),
              Opacity(
                opacity: fade,
                // Announced when the upload completes.
                child: Semantics(
                  liveRegion: uploaded,
                  child: Text(
                    uploaded
                        ? upload.uploadedTitle ?? upload.title
                        : upload.title,
                    style: text.titleMedium?.copyWith(color: colors.onSurface),
                  ),
                ),
              ),
              if (line != null)
                Opacity(
                  opacity: fade,
                  child: Text(
                    line,
                    style: text.bodyMedium?.copyWith(color: colors.onSurface),
                  ),
                ),
              Opacity(
                opacity: fade,
                child: Text(
                  upload.hint,
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (status == DsFileUploadStatus.uploading) ...[
                Opacity(
                  opacity: fade,
                  child: SizedBox(
                    height: DsSpacing.spacing4,
                    // Named by the title: the label below is the one
                    // announcement of the progress.
                    child: DsProgress(
                      value: upload.progress,
                      semanticLabel: upload.title,
                    ),
                  ),
                ),
                // Not a live region: it changes with every progress tick;
                // the percent is the progress bar's value.
                if (progressLabel != null)
                  Opacity(
                    opacity: fade,
                    child: Text(
                      progressLabel,
                      style: text.bodySmall?.copyWith(color: colors.onSurface),
                    ),
                  ),
              ],
              if (error && errorText != null)
                Opacity(
                  opacity: fade,
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      errorText,
                      style: text.bodySmall?.copyWith(color: colors.error),
                    ),
                  ),
                ),
              if (mainButton != null || removeLabel != null)
                Wrap(
                  spacing: DsSpacing.spacing8,
                  runSpacing: DsSpacing.spacing8,
                  children: [
                    // Idle: the card is the button, so its inner button is
                    // neither a second Tab stop nor a second announcement.
                    if (mainButton != null && idle)
                      ExcludeFocus(child: ExcludeSemantics(child: mainButton))
                    else
                      ?mainButton,
                    if (removeLabel != null)
                      DsButton(
                        label: removeLabel,
                        type: DsButtonType.text,
                        expand: false,
                        onPressed: live(upload.onRemove),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
