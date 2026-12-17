/// Layer 2. Figma collection `Spacing` (`spacing/<n>`), in dp.
abstract final class DsSpacing {
  static const double spacing0 = 0;
  static const double spacing2 = 2;
  static const double spacing4 = 4;
  static const double spacing8 = 8;
  static const double spacing12 = 12;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;
  static const double spacing32 = 32;
  static const double spacing40 = 40;
  static const double spacing48 = 48;
  static const double spacing64 = 64;

  /// Off the Figma spacing scale (not in [values]): the 10 inset product
  /// cards use at the bottom of the `Product/Shared/EventCard` stub, the
  /// top of the `Product/Shared/LocationCard` body and the bottom of its
  /// footer.
  static const double spacing10 = 10;

  static const List<double> values = [
    spacing0,
    spacing2,
    spacing4,
    spacing8,
    spacing12,
    spacing16,
    spacing20,
    spacing24,
    spacing32,
    spacing40,
    spacing48,
    spacing64,
  ];
}
