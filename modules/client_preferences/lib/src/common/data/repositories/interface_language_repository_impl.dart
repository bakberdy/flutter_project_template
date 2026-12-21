import 'package:client_preferences/src/common/data/datasources/settings_data_source.dart';
import 'package:client_preferences/src/common/domain/repositories/interface_language_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: InterfaceLanguageRepository)
class InterfaceLanguageRepositoryImpl implements InterfaceLanguageRepository {
  InterfaceLanguageRepositoryImpl(this._dataSource);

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
