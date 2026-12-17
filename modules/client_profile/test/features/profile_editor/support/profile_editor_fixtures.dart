import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_editor_data.dart';
import 'package:shared/shared.dart';

const almaty = CatalogCity(
  id: 'city-almaty',
  slug: 'almaty',
  name: 'Almaty',
  isDefault: true,
);

const astana = CatalogCity(
  id: 'city-astana',
  slug: 'astana',
  name: 'Astana',
  isDefault: false,
);

const hiking = CatalogCategory(
  id: 'cat-hiking',
  slug: 'hiking',
  name: 'Hiking',
  position: 2,
);

const board = CatalogCategory(
  id: 'cat-board',
  slug: 'board',
  name: 'Board games',
  position: 1,
);

const savedProfile = EditableProfile(
  displayName: 'Aida Nur',
  interestIds: ['cat-hiking'],
  languages: ['ru'],
  cityId: 'city-almaty',
);

const editorData = ProfileEditorData(
  profile: savedProfile,
  categories: [board, hiking],
  cities: [almaty, astana],
);
