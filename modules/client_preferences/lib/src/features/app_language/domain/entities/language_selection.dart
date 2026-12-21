import 'package:equatable/equatable.dart';

/// The interface language the user chose; a null [languageCode] is "system
/// default".
class LanguageSelection extends Equatable {
  const LanguageSelection(this.languageCode);

  final String? languageCode;

  /// Whether [code] can be chosen: every language but the chosen one.
  bool canChoose(String? code) => code != languageCode;

  @override
  List<Object?> get props => [languageCode];
}
