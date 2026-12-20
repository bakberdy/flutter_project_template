import 'package:client_preferences/src/common/data/datasources/settings_data_source.dart';
import 'package:client_preferences/src/common/domain/entities/consent.dart';
import 'package:client_preferences/src/features/consents/domain/repositories/consents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: ConsentsRepository)
class ConsentsRepositoryImpl implements ConsentsRepository {
  ConsentsRepositoryImpl(this._dataSource);

  final SettingsDataSource _dataSource;

  @override
  FutureEither<List<Consent>> consents({required String languageCode}) =>
      _run('consents', () async {
        final models = await _dataSource.consents(languageCode: languageCode);
        return [...models];
      });

  @override
  FutureEither<Consent> recordConsent({
    required Consent consent,
    required bool granted,
    required String languageCode,
  }) => _run(
    'recordConsent',
    () => _dataSource.recordConsent(
      code: consent.code,
      version: consent.version,
      granted: granted,
      languageCode: languageCode,
    ),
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
