import 'package:client_preferences/src/features/app_language/domain/repositories/selected_language_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The interface language the user chose, then every later change; null is
/// "system default".
@lazySingleton
class WatchUserLanguageUseCase
    implements ObservableUseCase<UserLanguage?, NoParams> {
  WatchUserLanguageUseCase(this._selected);

  final SelectedLanguageRepository _selected;

  @override
  StreamEither<UserLanguage?> connect(NoParams params) =>
      _selected.watch().map(Right.new);

  // The listener's cancel releases the language stream.
  @override
  Future<void> disconnect() async {}
}
