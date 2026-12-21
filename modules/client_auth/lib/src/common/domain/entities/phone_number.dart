import 'package:equatable/equatable.dart';

/// A phone number as entered: the dial code of the selected country, the
/// national digits typed so far and how many digits a full national number
/// of that country has.
class PhoneNumber extends Equatable {
  const PhoneNumber({
    required this.dialCode,
    required this.nationalNumber,
    required this.nationalLength,
  });

  /// With the plus, for example `+1`.
  final String dialCode;

  /// Digits only, for example `2025550143`.
  final String nationalNumber;

  /// Digits of a full national number, for example 10 for the United States.
  final int nationalLength;

  /// The E.164 value, for example `+15550001234`.
  String get e164 => '$dialCode$nationalNumber';

  /// Whether this is a full national number of its country that forms a
  /// valid E.164 value.
  bool get isComplete =>
      nationalNumber.length == nationalLength && _e164.hasMatch(e164);

  static final RegExp _e164 = RegExp(r'^\+[1-9]\d{7,14}$');

  @override
  List<Object?> get props => [dialCode, nationalNumber, nationalLength];
}
