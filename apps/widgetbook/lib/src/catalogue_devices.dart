import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:widgetbook/widgetbook.dart';

/// The phones and tablets of the catalogue's viewport picker: a use case is
/// drawn in a frame of the logical size, pixel ratio and safe areas of the
/// device, so it looks as it will there. Sizes are in logical pixels.
abstract final class CatalogueDevices {
  static const ViewportData iPhone17 = ViewportData(
    name: 'iPhone 17',
    width: 402,
    height: 874,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 62, bottom: 34),
  );

  static const ViewportData iPhone17ProMax = ViewportData(
    name: 'iPhone 17 Pro Max',
    width: 440,
    height: 956,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 62, bottom: 34),
  );

  static const ViewportData iPhoneAir = ViewportData(
    name: 'iPhone Air',
    width: 420,
    height: 912,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 62, bottom: 34),
  );

  /// The narrowest and shortest iPhone still in use, without a notch.
  static const ViewportData iPhoneSe = ViewportData(
    name: 'iPhone SE',
    width: 375,
    height: 667,
    pixelRatio: 2,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 20),
  );

  static const ViewportData galaxyS25 = ViewportData(
    name: 'Samsung Galaxy S25',
    width: 360,
    height: 780,
    pixelRatio: 3,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 32, bottom: 24),
  );

  static const ViewportData galaxyS25Ultra = ViewportData(
    name: 'Samsung Galaxy S25 Ultra',
    width: 412,
    height: 915,
    pixelRatio: 3.5,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 32, bottom: 24),
  );

  static const ViewportData pixel9 = ViewportData(
    name: 'Google Pixel 9',
    width: 412,
    height: 923,
    pixelRatio: 2.625,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 32, bottom: 24),
  );

  static const ViewportData iPadMini = ViewportData(
    name: 'iPad mini',
    width: 744,
    height: 1133,
    pixelRatio: 2,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 24, bottom: 20),
  );

  /// The iPad (A16) and the 11-inch iPad Air share this size.
  static const ViewportData iPad = ViewportData(
    name: 'iPad',
    width: 820,
    height: 1180,
    pixelRatio: 2,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 24, bottom: 20),
  );

  static const ViewportData iPadPro13 = ViewportData(
    name: 'iPad Pro 13-inch',
    width: 1032,
    height: 1376,
    pixelRatio: 2,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 24, bottom: 20),
  );

  /// The picker entries; the first is the one a use case opens in.
  static const List<ViewportData> all = [
    iPhone17,
    iPhone17ProMax,
    iPhoneAir,
    iPhoneSe,
    galaxyS25,
    galaxyS25Ultra,
    pixel9,
    iPadMini,
    iPad,
    iPadPro13,
  ];
}
