import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/models/consent_model.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dataSource);

  final SettingsDataSource _dataSource;

  @override
  FutureEither<List<Consent>> consents({required String languageCode}) =>
      _run('consents', () async {
        final models = await _dataSource.consents(languageCode: languageCode);
        return [for (final model in models) _toEntity(model)];
      });

  @override
  FutureEither<Consent> recordConsent({
    required Consent consent,
    required bool granted,
    required String languageCode,
  }) => _run('recordConsent', () async {
    final model = await _dataSource.recordConsent(
      code: consent.code,
      version: consent.version,
      granted: granted,
      languageCode: languageCode,
    );
    return _toEntity(model);
  });

  static Consent _toEntity(ConsentModel model) => Consent(
    code: model.code,
    version: model.version,
    title: model.title,
    description: model.description,
    granted: model.granted,
    withdrawable: model.withdrawable,
    resetForNewText: model.resetForNewText,
  );

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
