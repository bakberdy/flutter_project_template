import 'package:design_system/src/foundation/tokens/ds_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 4. Figma `Schemes/Brand` and `Schemes/On Brand`; `ColorScheme` has
/// no brand role.
@immutable
final class DsBrandColors extends ThemeExtension<DsBrandColors> {
  const DsBrandColors({required this.brand, required this.onBrand});

  DsBrandColors.fromPalette(DsPalette palette)
    : brand = palette.brand,
      onBrand = palette.onBrand;

  final Color brand;
  final Color onBrand;

  static final DsBrandColors light = DsBrandColors.fromPalette(
    DsPalette.light,
  );
  static final DsBrandColors dark = DsBrandColors.fromPalette(
    DsPalette.dark,
  );

  @override
  DsBrandColors copyWith({Color? brand, Color? onBrand}) => DsBrandColors(
    brand: brand ?? this.brand,
    onBrand: onBrand ?? this.onBrand,
  );

  @override
  DsBrandColors lerp(DsBrandColors? other, double t) {
    if (other == null) return this;
    return DsBrandColors(
      brand: Color.lerp(brand, other.brand, t) ?? brand,
      onBrand: Color.lerp(onBrand, other.onBrand, t) ?? onBrand,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DsBrandColors &&
          other.brand == brand &&
          other.onBrand == onBrand;

  @override
  int get hashCode => Object.hash(brand, onBrand);
}
