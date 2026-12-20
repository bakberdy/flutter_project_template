import 'package:design_system/src/common/containers/internal/ds_container_content.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/containers/internal/ds_surface.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Appearance` of `Shared/Container` and `Shared/Card`.
enum DsContainerAppearance {
  /// `Surface Container Highest`.
  filled,

  /// `Surface` with a 1 dp `Outline Variant` stroke.
  outlined,

  /// `Surface Container Low` with `Elevation/1`.
  elevated,
}

/// `Shared/Container`: a non-interactive surface (Corner/Large, padding 16,
/// gap 12) with an optional [title], a [body] slot and an optional text
/// action.
///
/// Fills the width its parent gives (at least 240 where the parent
/// allows; 240 where the width is unbounded) and hugs its height. It has
/// no hover or focus of its own; for a tappable surface use `DsCard`.
/// [title] null is `Show Title=false`; [actionLabel] null is `Show
/// Action=false`, and [onAction] null draws the action disabled.
class DsContainer extends StatelessWidget {
  const DsContainer({
    this.appearance = DsContainerAppearance.filled,
    this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : assert(
         title != null || body != null || actionLabel != null,
         'A container needs a title, a body or an action',
       );

  final DsContainerAppearance appearance;

  /// Figma `Title`, `title/medium`; announced as a heading.
  final String? title;

  /// Figma `Body`: usually a `Text`, drawn in `body/medium`, or any
  /// composition of the caller.
  final Widget? body;

  /// Figma `Action` label (`Shared/Button/Text`).
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => DsFiniteWidth(
    fallback: DsSize.containerMinWidth,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: DsSize.containerMinWidth),
      child: DsSurface(
        appearance: appearance,
        child: DsContainerContent(
          title: title,
          body: body,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
      ),
    ),
  );
}
