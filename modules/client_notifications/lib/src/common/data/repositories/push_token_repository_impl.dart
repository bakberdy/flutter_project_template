import 'package:client_notifications/src/common/data/datasources/device_locale_data_source.dart';
import 'package:client_notifications/src/common/data/datasources/push_token_data_source.dart';
import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/repositories/push_token_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Sends the token with the platform and the device's interface language
/// (push texts are written in it). Push is for phones only: on another
/// platform nothing is sent.
@Singleton(as: PushTokenRepository)
class PushTokenRepositoryImpl implements PushTokenRepository {
  PushTokenRepositoryImpl(this._dataSource, this._locale);

  static const _languages = {'ru', 'kk', 'en'};

  final PushTokenDataSource _dataSource;
  final DeviceLocaleDataSource _locale;

  @override
  FutureEither<void> register({
    required String token,
    required PushPermission permission,
  }) async {
    final platform = ClientPlatform.name;
    if (platform == null || (platform != 'ios' && platform != 'android')) {
      return const Right(null);
    }
    final language = _locale.languageCode;
    try {
      await _dataSource.register(
        token: token,
        platform: platform,
        language: _languages.contains(language) ? language : 'en',
        permission: permission.key,
      );
      return const Right(null);
    } on Object catch (e) {
      if (e is Exception) {
        return Left(await e.toFailure(source: '$runtimeType.register'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.register'));
    }
  }

  @override
  FutureEither<void> delete() async {
    try {
      await _dataSource.delete();
      return const Right(null);
    } on Object catch (e) {
      if (e is Exception) {
        return Left(await e.toFailure(source: '$runtimeType.delete'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.delete'));
    }
  }
}
