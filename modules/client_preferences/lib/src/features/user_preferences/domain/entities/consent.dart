import 'package:equatable/equatable.dart';

/// One consent the app asks for, and whether the user gave it.
class Consent extends Equatable {
  const Consent({
    required this.code,
    required this.version,
    required this.title,
    required this.description,
    required this.granted,
    this.withdrawable = true,
    this.resetForNewText = false,
  });

  /// A stable identifier from the data source, for example `diagnostics`.
  final String code;

  /// The version of the consent text; sent back with a change.
  final String version;
  final String title;
  final String description;
  final bool granted;

  /// False for a condition of the account: it is shown as given and cannot be
  /// changed here.
  final bool withdrawable;

  /// Withdrawn because its text changed; the user is told and asked again.
  final bool resetForNewText;

  Consent copyWith({bool? granted}) => Consent(
    code: code,
    version: version,
    title: title,
    description: description,
    granted: granted ?? this.granted,
    withdrawable: withdrawable,
    resetForNewText: resetForNewText && granted != true,
  );

  @override
  List<Object?> get props => [
    code,
    version,
    title,
    description,
    granted,
    withdrawable,
    resetForNewText,
  ];
}
