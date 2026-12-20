import 'package:client_preferences/src/features/app_language/domain/contracts/app_language_holder.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The interface language the user chose, then every later change; null is
/// "system default".
@lazySingleton
class WatchUserLanguageUseCase {
  WatchUserLanguageUseCase(this._holder);

  final AppLanguageHolder _holder;

  Stream<UserLanguage?> call() => _holder.watch();
}
