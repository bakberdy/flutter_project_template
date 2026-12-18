import 'package:client_preferences/src/common/domain/interface_language_sync.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_data_source.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: InterfaceLanguageSync)
class InterfaceLanguageSyncImpl implements InterfaceLanguageSync {
  InterfaceLanguageSyncImpl(this._dataSource);

  final SettingsDataSource _dataSource;

  @override
  FutureEither<Unit> push(String? languageCode) async {
    try {
      await _dataSource.updateInterfaceLanguage(languageCode);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.push'));
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.push'));
    }
  }
}
