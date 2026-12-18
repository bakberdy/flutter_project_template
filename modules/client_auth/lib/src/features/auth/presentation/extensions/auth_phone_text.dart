import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:design_system/design_system.dart';

/// [phone] grouped as the phone field shows it, for example
/// `+1 202 555 0143`.
String authPhoneText(PhoneNumber phone) => DsCountry.formatE164(phone.e164);
