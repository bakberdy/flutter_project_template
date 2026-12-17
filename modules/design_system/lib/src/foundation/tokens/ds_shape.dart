import 'package:flutter/painting.dart';

/// Layer 2. Figma collection `Shape/Corner/*`: corner sizes in dp, the same
/// values as [BorderRadius] (`radius*`) and as ready borders (`shape*`).
abstract final class DsShape {
  static const double none = 0;
  static const double extraSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double largeIncreased = 20;
  static const double extraLarge = 28;
  static const double extraLargeIncreased = 32;
  static const double extraExtraLarge = 48;
  static const double full = 1000;

  static const BorderRadius radiusNone = BorderRadius.zero;
  static const BorderRadius radiusExtraSmall = BorderRadius.all(
    Radius.circular(extraSmall),
  );
  static const BorderRadius radiusSmall = BorderRadius.all(
    Radius.circular(small),
  );
  static const BorderRadius radiusMedium = BorderRadius.all(
    Radius.circular(medium),
  );
  static const BorderRadius radiusLarge = BorderRadius.all(
    Radius.circular(large),
  );
  static const BorderRadius radiusLargeIncreased = BorderRadius.all(
    Radius.circular(largeIncreased),
  );
  static const BorderRadius radiusExtraLarge = BorderRadius.all(
    Radius.circular(extraLarge),
  );
  static const BorderRadius radiusExtraLargeIncreased = BorderRadius.all(
    Radius.circular(extraLargeIncreased),
  );
  static const BorderRadius radiusExtraExtraLarge = BorderRadius.all(
    Radius.circular(extraExtraLarge),
  );
  static const BorderRadius radiusFull = BorderRadius.all(
    Radius.circular(full),
  );

  /// Top corners only, for surfaces attached to the bottom edge.
  static const BorderRadius radiusExtraLargeTop = BorderRadius.vertical(
    top: Radius.circular(extraLarge),
  );

  static const RoundedRectangleBorder shapeNone = RoundedRectangleBorder();
  static const RoundedRectangleBorder shapeExtraSmall = RoundedRectangleBorder(
    borderRadius: radiusExtraSmall,
  );
  static const RoundedRectangleBorder shapeSmall = RoundedRectangleBorder(
    borderRadius: radiusSmall,
  );
  static const RoundedRectangleBorder shapeMedium = RoundedRectangleBorder(
    borderRadius: radiusMedium,
  );
  static const RoundedRectangleBorder shapeLarge = RoundedRectangleBorder(
    borderRadius: radiusLarge,
  );
  static const RoundedRectangleBorder shapeLargeIncreased =
      RoundedRectangleBorder(borderRadius: radiusLargeIncreased);
  static const RoundedRectangleBorder shapeExtraLarge = RoundedRectangleBorder(
    borderRadius: radiusExtraLarge,
  );
  static const RoundedRectangleBorder shapeExtraLargeIncreased =
      RoundedRectangleBorder(borderRadius: radiusExtraLargeIncreased);
  static const RoundedRectangleBorder shapeExtraExtraLarge =
      RoundedRectangleBorder(borderRadius: radiusExtraExtraLarge);
  static const RoundedRectangleBorder shapeExtraLargeTop =
      RoundedRectangleBorder(borderRadius: radiusExtraLargeTop);
  static const StadiumBorder shapeFull = StadiumBorder();
}
