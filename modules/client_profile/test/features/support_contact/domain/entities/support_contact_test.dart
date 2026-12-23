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

    test('a web address opens as it is', () {
      final contact = SupportContact.tryParse('https://example.com/help');

      expect(contact?.uri, Uri.parse('https://example.com/help'));
    });

    test('anything else is a phone number', () {
      final contact = SupportContact.tryParse('+1 202 555 0100');

      expect(contact?.uri, Uri.parse('tel:+12025550100'));
    });
  });
}
