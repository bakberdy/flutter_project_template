import 'package:design_system/src/common/actions/internal/ds_action_spinner.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The clipped body of `Shared/Image`, shared by `DsImage` and the
/// photos of `Shared/Gallery`: `Surface Container High` behind, the source
/// covering the box, and the `Status` the [image] provider reports.
///
/// Fills the size its parent gives it; the parent sets the ratio or height
/// and the [shape].
class DsImageSurface extends StatelessWidget {
  const DsImageSurface({
    required this.image,
    required this.shape,
    this.alt,
    this.errorMessage,
    super.key,
  });

  /// Null is `Status=Empty`.
  final ImageProvider? image;

  final OutlinedBorder shape;

  /// Figma `Alt`: makes the image an announced one; null hides the image
  /// from semantics, while the Error and Empty texts are still read.
  final String? alt;

  /// Figma `Error Message`, shown under the error icon; null shows the
  /// design-system "Couldn't load image".
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    final l10n = context.designL10n;
    final errorMessage = this.errorMessage ?? l10n.imageError;
    return ClipPath(
      clipper: ShapeBorderClipper(
        shape: shape,
        textDirection: Directionality.maybeOf(context),
      ),
      child: ColoredBox(
        color: context.dsColors.surfaceContainerHigh,
        child: SizedBox.expand(
          child: image == null
              ? _Semantics(
                  alt: alt,
                  value: l10n.imageEmpty,
                  readWithoutAlt: true,
                  child: const _StatusIcon(icon: DsIcons.image),
                )
              : Image(
                  image: image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  frameBuilder: (context, child, frame, synchronous) =>
                      frame == null && !synchronous
                      ? _Semantics(
                          alt: alt,
                          value: l10n.actionLoading,
                          child: const _Loading(),
                        )
                      : _Semantics(alt: alt, child: child),
                  errorBuilder: (context, error, stackTrace) => _Semantics(
                    alt: alt,
                    value: errorMessage,
                    readWithoutAlt: true,
                    child: _Error(message: errorMessage),
                  ),
                ),
        ),
      ),
    );
  }
}

/// An announced image named [alt] with the status as its value. Without
/// [alt] the image is hidden, but a status that is text ([readWithoutAlt]:
/// Error, Empty) is still read as [value].
class _Semantics extends StatelessWidget {
  const _Semantics({
    required this.alt,
    required this.child,
    this.value,
    this.readWithoutAlt = false,
  });

  final String? alt;
  final String? value;
  final bool readWithoutAlt;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final alt = this.alt;
    final value = this.value;
    final excluded = ExcludeSemantics(child: child);
    if (alt == null || alt.isEmpty) {
      if (!readWithoutAlt || value == null || value.isEmpty) return excluded;
      return Semantics(container: true, label: value, child: excluded);
    }
    return Semantics(
      container: true,
      image: true,
      label: alt,
      value: value,
      child: excluded,
    );
  }
}

/// `Status=Loading`: the `.Shared/Internal/Spinner` in `On Surface`,
/// static under reduced motion.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Center(
    child: DsActionSpinner(
      color: context.dsColors.onSurface,
      // Figma: "Reduced Motion — static spinner".
      value: MediaQuery.disableAnimationsOf(context) ? 0.75 : null,
    ),
  );
}

/// `Status=Empty`: the `Image` icon in `On Surface Variant`.
class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.icon});

  final DsIcons icon;

  @override
  Widget build(BuildContext context) => Center(
    child: DsIcon(
      icon,
      size: DsSize.icon,
      color: context.dsColors.onSurfaceVariant,
    ),
  );
}

/// `Status=Error`: the `Error` icon in `On Surface` and the message in
/// `label/medium` `On Surface Variant`, centred on up to two lines, gap 8.
/// A box too short for the message keeps only the icon, scaled down when
/// even the icon does not fit.
class _Error extends StatelessWidget {
  const _Error({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final style = context.dsText.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 12) *
        (style?.height ?? 1.2);
    final icon = DsIcon(
      DsIcons.error,
      size: DsSize.icon,
      color: scheme.onSurface,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxHeight - DsSize.icon - DsSpacing.spacing8;
        final lines = lineHeight <= 0
            ? 0
            : (room / lineHeight).floor().clamp(0, 2);
        if (message.isEmpty || lines == 0) {
          return Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: icon),
          );
        }
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing8,
            children: [
              icon,
              Text(
                message,
                textAlign: TextAlign.center,
                maxLines: lines,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ],
          ),
        );
      },
    );
  }
}
