import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What the editor shows: the saved profile and the catalogs to choose
/// from.
class ProfileEditorData extends Equatable {
  const ProfileEditorData({
    required this.profile,
    required this.categories,
    required this.cities,
  });

  final EditableProfile profile;
  final List<CatalogCategory> categories;
  final List<CatalogCity> cities;

  @override
  List<Object?> get props => [profile, categories, cities];
}
