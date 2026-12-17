import 'package:equatable/equatable.dart';

/// A phone number as entered: the dial code of the selected country, the
/// national digits typed so far and how many digits a full national number
/// of that country has (BRQ-01 S3.1).
class PhoneNumber extends Equatable {
  const PhoneNumber({
    required this.dialCode,
    required this.nationalNumber,
    required this.nationalLength,
  });

  /// With the plus, for example `+7`.
  final String dialCode;

  /// Digits only, for example `7011234567`.
  final String nationalNumber;

  /// Digits of a full national number, for example 10 for Kazakhstan.
  final int nationalLength;

  /// The E.164 value, for example `+77011234567`.
  String get e164 => '$dialCode$nationalNumber';

  @override
  List<Object?> get props => [dialCode, nationalNumber, nationalLength];
}
