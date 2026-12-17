import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/illustrations/ds_illustration.dart';
import 'package:design_system/src/foundation/illustrations/ds_illustration_art.dart';
import 'package:design_system/src/foundation/theme/ds_desktop_theme.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/StateView`: the empty, error, offline or missing-permission
/// state of a section or a list, inside the screen. A full-screen result
/// is `DsAnswerPage`.
///
/// A centred column (padding 24, gap 16): the decorative [illustration]
/// at 160 × 120, the [title] (`title/large` `On Surface`), the
/// [description] (`body/medium` `On Surface Variant`) and, when
/// [actionLabel] is given (`Show Action`), a `Shared/Button/Primary` Medium
/// across the width, or hugging its label with [expandAction] false (a
/// label needs its callback). The title is a heading.
/// Texts wrap and are never cut. Fills the width its
/// parent gives (358 where it is unbounded).
class DsStateView extends StatelessWidget {
  const DsStateView({
    required this.title,
    required this.description,
    required this.illustration,
    this.actionLabel,
    this.onAction,
    this.actionLoading = false,
    this.expandAction,
    super.key,
  }) : assert(
         actionLabel == null || onAction != null,
         'An action label needs its callback',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Description`.
  final String description;

  /// Figma `Illustration`: the scene the caller supplies (the design system
  /// holds none).
  final DsIllustrationArt illustration;

  /// Figma `Show Action` and its label; null hides the action.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The action is running (for example a retry): its button shows its
  /// loading state and ignores taps while the view stays as it is.
  final bool actionLoading;

  /// Whether the action fills the width; false hugs its label, centred.
  /// Null fills it on a phone and hugs under [DsDesktopTheme].
  final bool? expandAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final actionLabel = this.actionLabel;

    return DsFiniteWidth(
      fallback: DsSize.stateViewDefaultWidth,
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpacing.spacing16,
          children: [
            Center(
              child: DsIllustration(
                illustration,
                width: DsSize.stateViewIllustrationWidth,
              ),
            ),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
              ),
            ),
            Text(
              description,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (actionLabel != null)
              Align(
                heightFactor: 1,
                child: DsButton(
                  label: actionLabel,
                  onPressed: onAction,
                  loading: actionLoading,
                  expand: expandAction ?? !DsDesktopTheme.of(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
