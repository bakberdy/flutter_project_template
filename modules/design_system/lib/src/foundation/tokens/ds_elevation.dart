/// One drop shadow of a Figma elevation effect style. The x offset is
/// always 0 and the color is the scheme shadow at `opacity`.
typedef DsElevationShadow = ({
  double y,
  double blur,
  double spread,
  double opacity,
});

/// Layer 2. Figma effect styles `Elevation/0` and
/// `M3/Elevation Light|Dark/1–5`. Light and dark hold the same shadows.
abstract final class DsElevation {
  static const double keyOpacity = 0.30;
  static const double ambientOpacity = 0.15;

  static const List<DsElevationShadow> level0 = [];
  static const List<DsElevationShadow> level1 = [
    (y: 1, blur: 2, spread: 0, opacity: keyOpacity),
    (y: 1, blur: 3, spread: 1, opacity: ambientOpacity),
  ];
  static const List<DsElevationShadow> level2 = [
    (y: 1, blur: 2, spread: 0, opacity: keyOpacity),
    (y: 2, blur: 6, spread: 2, opacity: ambientOpacity),
  ];
  static const List<DsElevationShadow> level3 = [
    (y: 1, blur: 3, spread: 0, opacity: keyOpacity),
    (y: 4, blur: 8, spread: 3, opacity: ambientOpacity),
  ];
  static const List<DsElevationShadow> level4 = [
    (y: 2, blur: 3, spread: 0, opacity: keyOpacity),
    (y: 6, blur: 10, spread: 4, opacity: ambientOpacity),
  ];
  static const List<DsElevationShadow> level5 = [
    (y: 4, blur: 4, spread: 0, opacity: keyOpacity),
    (y: 8, blur: 12, spread: 6, opacity: ambientOpacity),
  ];

  /// Material `elevation` arguments for component themes that only accept a
  /// number. They select the Material shadow nearest to the Figma level;
  /// widgets that must match Figma exactly paint the `level*` lists.
  static const double materialLevel0 = 0;
  static const double materialLevel1 = 1;
  static const double materialLevel3 = 6;
}
