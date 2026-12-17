import 'package:equatable/equatable.dart';

/// The parts of the own profile the editor changes (BRQ-02 S4.1): name,
/// interests, spoken languages and city. Avatar and cover are not edited
/// here (R14).
class EditableProfile extends Equatable {
  const EditableProfile({
    required this.displayName,
    required this.interestIds,
    required this.languages,
    required this.cityId,
  });

  final String displayName;

  /// Catalog ids of the chosen interests.
  final List<String> interestIds;

  /// Codes: `ru`, `kk`, `en`, `other`.
  final List<String> languages;
  final String cityId;

  EditableProfile copyWith({
    String? displayName,
    List<String>? interestIds,
    List<String>? languages,
    String? cityId,
  }) => EditableProfile(
    displayName: displayName ?? this.displayName,
    interestIds: interestIds ?? this.interestIds,
    languages: languages ?? this.languages,
    cityId: cityId ?? this.cityId,
  );

  /// Same values; the order of interests and languages does not matter.
  bool sameAs(EditableProfile other) =>
      displayName == other.displayName &&
      cityId == other.cityId &&
      _sameSet(interestIds, other.interestIds) &&
      _sameSet(languages, other.languages);

  static bool _sameSet(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);

  @override
  List<Object?> get props => [displayName, interestIds, languages, cityId];
}
