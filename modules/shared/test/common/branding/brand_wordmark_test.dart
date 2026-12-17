import 'package:brand/brand_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('the wordmark is the app name from BrandConfig in lowercase', () {
    expect(BrandConfig.appName, isNotEmpty, reason: 'pass the brand file');
    expect(brandWordmark, BrandConfig.appName.toLowerCase());
    expect(brandWordmark, brandWordmark.toLowerCase());
  });
}
