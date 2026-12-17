import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// Resolved paint of one action: what the Figma layers `Background`,
/// stroke, `Label`/icons, `State Layer` and `Focus Ring` show in the current
/// availability.
@immutable
class DsActionStyle {
  const DsActionStyle({
    required this.content,
    required this.stateLayer,
    required this.focusRing,
    this.background,
    this.border,
    this.shadows = const [],
  });

  /// Disabled paint shared by every filled action: `On Surface` at the
  /// disabled container and content opacities.
  factory DsActionStyle.disabled(
    ColorScheme scheme, {
    required Color focusRing,
    bool filled = true,
    BorderSide? border,
  }) => DsActionStyle(
    background: filled
        ? scheme.onSurface.withValues(alpha: DsState.disabledContainer)
        : null,
    content: scheme.onSurface.withValues(alpha: DsState.disabledContent),
    stateLayer: scheme.onSurface,
    focusRing: focusRing,
    border: border,
  );

  /// Fill of `Background`; null leaves the action unfilled.
  final Color? background;

  /// Stroke of the container; null draws none.
  final BorderSide? border;

  /// Color of the label, icons and spinner.
  final Color content;

  /// Color of `State Layer`, drawn at the `DsState` opacities.
  final Color stateLayer;

  /// Color of the 2 dp inner `Focus Ring`.
  final Color focusRing;

  /// Elevation of the container.
  final List<BoxShadow> shadows;
}
