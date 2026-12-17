import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:design_system/design_system.dart';

/// [phone] grouped as the phone field shows it, for example
/// `+7 701 123 45 67`.
String authPhoneText(PhoneNumber phone) {
  final country = DsCountry.fromDialCode(phone.dialCode);
  final national = country == null
      ? phone.nationalNumber
      : country.formatNational(phone.nationalNumber);
  return '${phone.dialCode} $national';
}
