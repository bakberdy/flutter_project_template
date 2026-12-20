/// One consent as a settings data source reports it, already in the language
/// that was asked for.
class ConsentModel {
  const ConsentModel({
    required this.code,
    required this.version,
    required this.title,
    required this.description,
    required this.granted,
    this.withdrawable = true,
    this.resetForNewText = false,
  });

  /// A stable identifier of the consent, for example `diagnostics`.
  final String code;

  /// The version of the consent text the state refers to.
  final String version;
  final String title;
  final String description;
  final bool granted;

  /// False when the consent is a condition of the account: it is shown as
  /// given and cannot be changed in the settings.
  final bool withdrawable;

  /// The consent was withdrawn because its text changed; the user is asked
  /// again.
  final bool resetForNewText;
}
