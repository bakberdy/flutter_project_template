import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/containers/ds_container.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/containers/internal/ds_surface.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Shared/Callout`.
enum DsCalloutSize {
  /// Padding 16, gap 12, title `headline/small`,
  /// actions stacked at full width.
  compact,

  /// Padding 32, gap 16, title `display/small`, actions in a
  /// row that hug their labels.
  large,
}

/// Figma property `Appearance` of `Shared/Callout`.
enum DsCalloutAppearance {
  /// `Surface Container`.
  filled,

  /// `Surface` with a 1 dp `Outline Variant` stroke.
  outlined,
}

/// `Shared/Callout`: the meaningful block of a screen (hero, promo, the
/// next plan, the participation block) with an optional overline, a
/// title, an optional description and up to two actions, on a Corner/Large
/// surface: Compact pads 20 with 20 between the blocks and stacks the
/// actions; Large pads 40 with 24 and puts the actions in a row.
///
/// Fills the width its parent gives (240 where it is unbounded) and hugs
/// its height; texts wrap.
/// [overline], [description] and the action labels null are the Figma
/// `Show …=false` properties; an action whose callback is null is drawn
/// disabled. The title is announced as a heading.
class DsCallout extends StatelessWidget {
  const DsCallout({
    required this.title,
    this.size = DsCalloutSize.compact,
    this.appearance = DsCalloutAppearance.filled,
    this.overline,
    this.description,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    super.key,
  }) : assert(title != '', 'A callout needs a title');

  /// Figma `Title`.
  final String title;
  final DsCalloutSize size;
  final DsCalloutAppearance appearance;

  /// Figma `Overline`, `label/large` `On Surface Variant`.
  final String? overline;

  /// Figma `Description`, `body/large` `On Surface Variant`.
  final String? description;

  /// Figma `Primary Action` (`Shared/Button/Primary`, Medium).
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  /// Figma `Secondary Action` (`Shared/Button/Outlined`, Medium).
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final compact = size == DsCalloutSize.compact;
    final overline = this.overline;
    final description = this.description;
    final primaryLabel = primaryActionLabel;
    final secondaryLabel = secondaryActionLabel;
    final actions = [
      if (primaryLabel != null)
        DsButton(
          label: primaryLabel,
          onPressed: onPrimaryAction,
          expand: compact,
        ),
      if (secondaryLabel != null)
        DsButton(
          label: secondaryLabel,
          onPressed: onSecondaryAction,
          type: DsButtonType.outlined,
          expand: compact,
        ),
    ];

    return DsFiniteWidth(
      fallback: DsSize.containerMinWidth,
      child: DsSurface(
        appearance: appearance == DsCalloutAppearance.filled
            ? DsContainerAppearance.filled
            : DsContainerAppearance.outlined,
        background: appearance == DsCalloutAppearance.filled
            ? scheme.surfaceContainer
            : null,
        child: Padding(
          padding: EdgeInsets.all(
            compact ? DsSpacing.spacing20 : DsSpacing.spacing40,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: compact ? DsSpacing.spacing20 : DsSpacing.spacing24,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: DsSpacing.spacing8,
                children: [
                  if (overline != null)
                    Text(
                      overline,
                      style: text.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: (compact ? text.headlineSmall : text.displaySmall)
                          ?.copyWith(color: scheme.onSurface),
                    ),
                  ),
                  if (description != null)
                    Text(
                      description,
                      style: text.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              if (actions.isNotEmpty && compact)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: DsSpacing.spacing12,
                  children: actions,
                ),
              if (actions.isNotEmpty && !compact)
                Wrap(
                  spacing: DsSpacing.spacing12,
                  runSpacing: DsSpacing.spacing12,
                  children: actions,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
