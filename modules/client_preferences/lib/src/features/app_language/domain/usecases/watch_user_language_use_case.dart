import 'package:client_preferences/src/features/app_language/domain/repositories/selected_language_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The interface language the user chose, then every later change; null is
/// "system default".
@lazySingleton
class WatchUserLanguageUseCase {
  WatchUserLanguageUseCase(this._selected);

  final SelectedLanguageRepository _selected;

  Stream<UserLanguage?> call() => _selected.watch();
}
