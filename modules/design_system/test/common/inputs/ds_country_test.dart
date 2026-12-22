import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('groups the number of a known country', () {
    expect(DsCountry.formatE164('+12025550143'), '+1 202 555 0143');
    expect(DsCountry.formatE164('+77771234567'), '+7 777 123 45 67');
    expect(DsCountry.formatE164('+442071234567'), '+44 2071 234567');
  });

  test('keeps every digit that follows the dial code', () {
    expect(DsCountry.formatE164('+78005553535'), '+7 800 555 35 35');
  });

  test('regroups a number that already has spaces', () {
    expect(DsCountry.formatE164('+7 777 1234567'), '+7 777 123 45 67');
  });

  test('keeps a short number grouped as far as it goes', () {
    expect(DsCountry.formatE164('+7777123'), '+7 777 123');
  });

  test('leaves other numbers as they are', () {
    expect(DsCountry.formatE164('+330123456789'), '+330123456789');
    expect(DsCountry.formatE164('87771234567'), '87771234567');
  });
}
