import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/theme/ds_desktop_theme.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Tone` of `Shared/StatusLabel`. The icons Figma shows by
/// default are noted per tone.
enum DsStatusTone {
  /// `Surface Container High`; icon `Info`.
  neutral,

  /// `Secondary Container` with a `Brand` stroke; icon `Info`.
  info,

  /// `Surface Container Highest` with a `Primary` stroke; icon
  /// `Status/Success`.
  success,

  /// `Tertiary Container`; icon `Warning`.
  warning,

  /// `Error Container`; icon `Error`.
  error,
}

/// `Shared/StatusLabel`: a static status, for example a user's state or a
/// role. Interactive values are chips instead.
///
/// Hugs its content (at least 32 high, padding 8, gap 8, Corner/Small);
/// in a bounded width the label ellipsizes on one line. Screen readers
/// read the label as text. [icon] null is `Show Icon=false`; the colour
/// of the tone never carries the meaning alone, the label does. Under
/// [DsDesktopTheme] (the Web Admin, Figma `Emphasis=Quiet`) no tone has
/// a stroke.
class DsStatusLabel extends StatelessWidget {
  const DsStatusLabel({
    required this.label,
    this.tone = DsStatusTone.neutral,
    this.icon,
    this.maxLines = 1,
    super.key,
  }) : assert(label != '', 'A status label needs a label');

  /// Figma `Label`.
  final String label;

  final DsStatusTone tone;

  /// Figma `Show Icon` and the 16 dp glyph.
  final DsIcons? icon;

  /// Lines before the label ellipsizes; null wraps the whole text, for a
  /// label that can be read nowhere else.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final brand = context.dsBrand;
    final (
      Color background,
      Color? stroke,
      Color content,
      Color glyph,
    ) = switch (tone) {
      DsStatusTone.neutral => (
        scheme.surfaceContainerHigh,
        null,
        scheme.onSurface,
        scheme.onSurfaceVariant,
      ),
      DsStatusTone.info => (
        scheme.secondaryContainer,
        brand.brand,
        scheme.onSecondaryContainer,
        brand.brand,
      ),
      DsStatusTone.success => (
        scheme.surfaceContainerHighest,
        scheme.primary,
        scheme.onSurface,
        scheme.primary,
      ),
      DsStatusTone.warning => (
        scheme.tertiaryContainer,
        null,
        scheme.onTertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      DsStatusTone.error => (
        scheme.errorContainer,
        null,
        scheme.onErrorContainer,
        scheme.onErrorContainer,
      ),
    };
    final icon = this.icon;
    final outlined = stroke != null && !DsDesktopTheme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: DsSize.statusLabelMinHeight,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: background,
          shape: DsShape.shapeSmall.copyWith(
            side: outlined ? BorderSide(color: stroke) : BorderSide.none,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing8),
          // Loose: the label ellipsizes in a bounded width and takes its
          // natural one in an unbounded row.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                DsIcon(icon, size: DsSize.iconSmall, color: glyph),
                const SizedBox(width: DsSpacing.spacing8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: maxLines,
                  overflow: maxLines == null ? null : TextOverflow.ellipsis,
                  style: context.dsText.labelLarge?.copyWith(color: content),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
