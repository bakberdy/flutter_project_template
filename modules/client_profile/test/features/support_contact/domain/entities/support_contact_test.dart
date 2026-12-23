import 'package:client_profile/src/features/support_contact/domain/entities/support_contact.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SupportContact.tryParse', () {
    test('nothing configured means no contact', () {
      expect(SupportContact.tryParse(null), isNull);
      expect(SupportContact.tryParse(''), isNull);
      expect(SupportContact.tryParse('   '), isNull);
    });

    test('an address with an at sign opens the mail app', () {
      final contact = SupportContact.tryParse(' help@example.com ');

      expect(contact?.label, 'help@example.com');
      expect(contact?.uri, Uri.parse('mailto:help@example.com'));
    });

    test('an address with a scheme stays as it is', () {
      for (final value in [
        'https://example.com/help',
        'http://example.com/help',
        'mailto:help@example.com',
        'tel:+12025550100',
        'exampleapp://open',
      ]) {
        final contact = SupportContact.tryParse(value);

        expect(contact?.uri, Uri.parse(value), reason: value);
      }
    });

    test('an address that cannot be read means no contact', () {
      expect(SupportContact.tryParse('https://example.com:port'), isNull);
    });

    test('anything else is a phone number', () {
      final contact = SupportContact.tryParse('+1 202 555 0100');

      expect(contact?.uri, Uri.parse('tel:+12025550100'));
    });
  });
}
