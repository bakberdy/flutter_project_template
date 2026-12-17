import 'package:design_system/src/foundation/tokens/ds_elevation.dart';
import 'package:design_system/src/foundation/tokens/ds_focus.dart';
import 'package:design_system/src/foundation/tokens/ds_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 4. Figma elevation effect styles as shadow lists, and the focus
/// indicator. Flutter's `elevation` renders differently from Figma, so
/// widgets that must match paint these shadows themselves.
@immutable
final class DsElevations extends ThemeExtension<DsElevations> {
  const DsElevations({
    required this.level0,
    required this.level1,
    required this.level2,
    required this.level3,
    required this.level4,
    required this.level5,
    required this.focusIndicator,
  });

  /// Shadows use the palette shadow color; the focus ring uses the palette
  /// primary, so it follows the active mode.
  DsElevations.fromPalette(DsPalette palette)
    : level0 = _shadows(palette, DsElevation.level0),
      level1 = _shadows(palette, DsElevation.level1),
      level2 = _shadows(palette, DsElevation.level2),
      level3 = _shadows(palette, DsElevation.level3),
      level4 = _shadows(palette, DsElevation.level4),
      level5 = _shadows(palette, DsElevation.level5),
      focusIndicator = BorderSide(
        color: palette.primary,
        width: DsFocus.width,
        // Stated on purpose: the ring must stay inside the bounds.
        // ignore: avoid_redundant_argument_values
        strokeAlign: BorderSide.strokeAlignInside,
      );

  final List<BoxShadow> level0;
  final List<BoxShadow> level1;
  final List<BoxShadow> level2;
  final List<BoxShadow> level3;
  final List<BoxShadow> level4;
  final List<BoxShadow> level5;

  /// Figma `Focus/Indicator`: a ring of `DsFocus.width` drawn
  /// inside the component bounds. Paint it as a border side of the focused
  /// component's shape.
  final BorderSide focusIndicator;

  static final DsElevations light = DsElevations.fromPalette(
    DsPalette.light,
  );
  static final DsElevations dark = DsElevations.fromPalette(
    DsPalette.dark,
  );

  static List<BoxShadow> _shadows(
    DsPalette palette,
    List<DsElevationShadow> level,
  ) => List.unmodifiable([
    for (final shadow in level)
      BoxShadow(
        color: palette.shadow.withValues(alpha: shadow.opacity),
        offset: Offset(0, shadow.y),
        blurRadius: shadow.blur,
        spreadRadius: shadow.spread,
      ),
  ]);

  @override
  DsElevations copyWith({
    List<BoxShadow>? level0,
    List<BoxShadow>? level1,
    List<BoxShadow>? level2,
    List<BoxShadow>? level3,
    List<BoxShadow>? level4,
    List<BoxShadow>? level5,
    BorderSide? focusIndicator,
  }) => DsElevations(
    level0: level0 ?? this.level0,
    level1: level1 ?? this.level1,
    level2: level2 ?? this.level2,
    level3: level3 ?? this.level3,
    level4: level4 ?? this.level4,
    level5: level5 ?? this.level5,
    focusIndicator: focusIndicator ?? this.focusIndicator,
  );

  @override
  DsElevations lerp(DsElevations? other, double t) {
    if (other == null) return this;
    return DsElevations(
      level0: BoxShadow.lerpList(level0, other.level0, t) ?? level0,
      level1: BoxShadow.lerpList(level1, other.level1, t) ?? level1,
      level2: BoxShadow.lerpList(level2, other.level2, t) ?? level2,
      level3: BoxShadow.lerpList(level3, other.level3, t) ?? level3,
      level4: BoxShadow.lerpList(level4, other.level4, t) ?? level4,
      level5: BoxShadow.lerpList(level5, other.level5, t) ?? level5,
      focusIndicator: BorderSide.lerp(focusIndicator, other.focusIndicator, t),
    );
  }
}
