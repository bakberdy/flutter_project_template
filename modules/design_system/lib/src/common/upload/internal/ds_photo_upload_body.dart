import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/feedback/ds_progress.dart';
import 'package:design_system/src/common/upload/ds_photo_upload_status.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// The photo field of `Mobile/PhotoUpload` and `Desktop/PhotoUpload`: both
/// Figma sets share the layer tree and bindings; only the default width and
/// the desktop drag-over outline differ. Documented on the public widgets.
class DsPhotoUploadBody extends StatelessWidget {
  const DsPhotoUploadBody({
    required this.label,
    required this.hint,
    required this.chooseLabel,
    required this.requirements,
    required this.status,
    required this.preview,
    required this.previewLabel,
    required this.filename,
    required this.statusText,
    required this.progress,
    required this.uploadLabel,
    required this.removeLabel,
    required this.cancelLabel,
    required this.onChoose,
    required this.onUpload,
    required this.onRemove,
    required this.onCancel,
    required this.enabled,
    required this.defaultWidth,
    this.dragOver = false,
    super.key,
  });

  final String label;
  final String hint;
  final String chooseLabel;
  final String requirements;
  final DsPhotoUploadStatus status;
  final ImageProvider? preview;
  final String? previewLabel;
  final String? filename;
  final String? statusText;
  final double? progress;
  final String? uploadLabel;
  final String? removeLabel;
  final String? cancelLabel;
  final VoidCallback? onChoose;
  final VoidCallback? onUpload;
  final VoidCallback? onRemove;
  final VoidCallback? onCancel;
  final bool enabled;

  /// Width used inside an unbounded row: 408 mobile, 560 desktop.
  final double defaultWidth;

  /// Desktop drag-over: the preview is outlined 2 dp `Primary`.
  final bool dragOver;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final text = context.dsText;
    final empty = status == DsPhotoUploadStatus.empty;
    final filename = this.filename;
    final statusText = this.statusText;
    final uploadLabel = this.uploadLabel;
    final removeLabel = this.removeLabel;
    final cancelLabel = this.cancelLabel;
    final canUpload =
        status == DsPhotoUploadStatus.selected ||
        status == DsPhotoUploadStatus.error;
    final canRemove = canUpload || status == DsPhotoUploadStatus.uploaded;
    final uploading = status == DsPhotoUploadStatus.uploading;
    VoidCallback? live(VoidCallback? callback) => enabled ? callback : null;
    // Disabled: fills and non-button content at 38 %; buttons draw their
    // own disabled style, so nothing is dimmed twice.
    final fade = enabled ? DsState.opaque : DsState.disabledContent;

    final body = Container(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(
          alpha: colors.surfaceContainerLow.a * fade,
        ),
        borderRadius: DsShape.radiusLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing12,
        children: [
          Opacity(
            opacity: fade,
            child: Text(
              label,
              style: text.titleMedium?.copyWith(color: colors.onSurface),
            ),
          ),
          _Preview(
            image: empty ? null : preview,
            imageLabel: previewLabel ?? filename ?? label,
            fade: fade,
            dragOver: dragOver && enabled,
            prompt: empty
                ? _EmptyPrompt(
                    hint: hint,
                    chooseLabel: chooseLabel,
                    onChoose: live(onChoose),
                    fade: fade,
                  )
                : null,
          ),
          if (!empty && filename != null)
            Opacity(
              opacity: fade,
              child: Text(
                filename,
                style: text.bodyMedium?.copyWith(color: colors.onSurface),
              ),
            ),
          if (!empty && statusText != null)
            Opacity(
              opacity: fade,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  statusText,
                  style: text.bodySmall?.copyWith(
                    color: status == DsPhotoUploadStatus.error
                        ? colors.error
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          Opacity(
            opacity: fade,
            child: Text(
              requirements,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          // Named by the field label: the status line above is the one
          // announcement of the state.
          if (uploading)
            Opacity(
              opacity: fade,
              child: DsProgress(value: progress, semanticLabel: label),
            ),
          if (canUpload && uploadLabel != null)
            DsButton(label: uploadLabel, onPressed: live(onUpload)),
          if (uploading && cancelLabel != null)
            DsButton(
              label: cancelLabel,
              type: DsButtonType.text,
              onPressed: live(onCancel),
            ),
          if (canRemove && removeLabel != null)
            DsButton(
              label: removeLabel,
              type: DsButtonType.text,
              onPressed: live(onRemove),
            ),
        ],
      ),
    );

    return DsFiniteWidth(
      fallback: defaultWidth,
      child: body,
    );
  }
}

/// The 184 high preview box: [prompt] when empty, otherwise [image]
/// covering it (an image named [imageLabel]), or the `Image` icon while
/// there is none or it fails. [fade] dims the fill and the picture;
/// [dragOver] outlines the box 2 dp `Primary`.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.image,
    required this.imageLabel,
    required this.fade,
    required this.dragOver,
    required this.prompt,
  });

  final ImageProvider? image;
  final String imageLabel;
  final double fade;
  final bool dragOver;
  final Widget? prompt;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final image = this.image;
    final prompt = this.prompt;
    const placeholder = Center(child: DsIcon(DsIcons.image));
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: DsSize.photoUploadPreview,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(
            alpha: colors.surfaceContainerHighest.a * fade,
          ),
          borderRadius: DsShape.radiusMedium,
        ),
        child: DecoratedBox(
          // Desktop drag-over: drawn over the photo, inside the box.
          position: DecorationPosition.foreground,
          decoration: dragOver
              ? ShapeDecoration(
                  shape: DsShape.shapeMedium.copyWith(
                    side: context.dsElevations.focusIndicator.copyWith(
                      color: colors.primary,
                    ),
                  ),
                )
              : const BoxDecoration(),
          child: IconTheme.merge(
            data: IconThemeData(color: colors.onSurfaceVariant),
            child:
                prompt ??
                Opacity(
                  opacity: fade,
                  child: SizedBox(
                    height: DsSize.photoUploadPreview,
                    child: image == null
                        ? placeholder
                        : Semantics(
                            image: true,
                            label: imageLabel,
                            child: ClipRRect(
                              borderRadius: DsShape.radiusMedium,
                              child: Image(
                                image: image,
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                                errorBuilder: (context, error, stackTrace) =>
                                    placeholder,
                              ),
                            ),
                          ),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// Figma Empty preview: `Add` 24, the hint and the choose button, gap 8,
/// centred.
class _EmptyPrompt extends StatelessWidget {
  const _EmptyPrompt({
    required this.hint,
    required this.chooseLabel,
    required this.onChoose,
    required this.fade,
  });

  final String hint;
  final String chooseLabel;
  final VoidCallback? onChoose;
  final double fade;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    return Padding(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: DsSpacing.spacing8,
        children: [
          Opacity(opacity: fade, child: const DsIcon(DsIcons.add)),
          Opacity(
            opacity: fade,
            child: Text(
              hint,
              textAlign: TextAlign.center,
              style: context.dsText.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          DsButton(
            label: chooseLabel,
            type: DsButtonType.outlined,
            expand: false,
            onPressed: onChoose,
          ),
        ],
      ),
    );
  }
}
