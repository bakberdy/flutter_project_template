import 'package:client_preferences/src/common/domain/interface_language_sync.dart';
import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: InterfaceLanguageSync)
class InterfaceLanguageSyncImpl implements InterfaceLanguageSync {
  InterfaceLanguageSyncImpl(this._remote);

  final SettingsRemoteDataSource _remote;

  @override
  FutureEither<Unit> push(String? languageCode) async {
    try {
      await _remote.updateSettings(
        UserSettingsUpdateRequest(
          interfaceLanguage: switch (languageCode) {
            'ru' => UserInterfaceLanguage.ru,
            'kk' => UserInterfaceLanguage.kk,
            'en' => UserInterfaceLanguage.en,
            _ => UserInterfaceLanguage.system,
          },
        ),
      );
      return const Right(unit);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.push'));
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.push'));
    }
  }
}
