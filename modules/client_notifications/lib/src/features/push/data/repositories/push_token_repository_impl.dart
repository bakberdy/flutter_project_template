import 'package:client_notifications/src/features/push/data/datasources/push_token_remote_data_source.dart';
import 'package:client_notifications/src/features/push/domain/contracts/device_locale_reader.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/repositories/push_token_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Sends the token with the platform and the device's interface language
/// (push texts are written in it, BRQ-10 R5). There is no web push: on
/// another platform nothing is sent.
@Singleton(as: PushTokenRepository)
class PushTokenRepositoryImpl implements PushTokenRepository {
  PushTokenRepositoryImpl(this._remote, this._locale);

  static const _languages = {'ru', 'kk', 'en'};

  final PushTokenRemoteDataSource _remote;
  final DeviceLocaleReader _locale;

  @override
  FutureEither<void> register({
    required String token,
    required PushPermission permission,
  }) async {
    final platform = ClientHeadersProvider.clientPlatform;
    if (platform != 'ios' && platform != 'android') return const Right(null);
    final language = _locale.languageCode;
    try {
      await _remote.register({
        'token': token,
        'platform': platform,
        'language': _languages.contains(language) ? language : 'ru',
        'permission': permission.contractKey,
      });
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.register'));
    }
  }

  @override
  FutureEither<void> delete() async {
    try {
      await _remote.delete();
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.delete'));
    }
  }
}
