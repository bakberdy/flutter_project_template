import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ButtonStatus', () {
    test('only an enabled button can be pressed', () {
      expect(ButtonStatus.enabled.isEnabled, isTrue);
      expect(ButtonStatus.disabled.isEnabled, isFalse);
      expect(ButtonStatus.loading.isEnabled, isFalse);
    });

    test('only a loading button reports loading', () {
      expect(ButtonStatus.loading.isLoading, isTrue);
      expect(ButtonStatus.enabled.isLoading, isFalse);
      expect(ButtonStatus.disabled.isLoading, isFalse);
    });

    test('fromEnabled maps a flag onto enabled or disabled', () {
      expect(ButtonStatus.fromEnabled(enabled: true), ButtonStatus.enabled);
      expect(ButtonStatus.fromEnabled(enabled: false), ButtonStatus.disabled);
    });
  });
}
