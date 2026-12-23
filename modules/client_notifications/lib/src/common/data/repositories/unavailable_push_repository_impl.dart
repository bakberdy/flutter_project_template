import 'package:app_settings/app_settings.dart';
import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/failures/push_settings_not_opened_failure.dart';
import 'package:client_notifications/src/common/domain/failures/push_unavailable_failure.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The [PushRepository] of a build without a push provider. It says honestly
/// that push is unavailable: the permission cannot be read or asked
/// ([PushUnavailableFailure], so the notification center shows no push
/// prompt), there is no token (so nothing is registered with the backend) and
/// no push ever arrives. In-app notifications in the center are unaffected.
/// Opening the OS notification settings still works.
///
/// Registered in a `no-gms` build; a `gms` build registers
/// `FirebasePushRepositoryImpl`.
@noGmsServices
@LazySingleton(as: PushRepository)
class UnavailablePushRepositoryImpl implements PushRepository {
  static const _source = 'UnavailablePushRepositoryImpl';

  @override
  FutureEither<PushPermission> permission() async =>
      const Left(PushUnavailableFailure(source: _source));

  @override
  FutureEither<PushPermission> requestPermission() async =>
      const Left(PushUnavailableFailure(source: _source));

  @override
  FutureEither<String?> token() async => const Right(null);

  @override
  FutureEither<Unit> deleteToken() async => const Right(unit);

  @override
  StreamEither<String> get tokenRefreshes => const Stream.empty();

  @override
  StreamEither<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  StreamEither<PushMessage> get openedMessages => const Stream.empty();

  @override
  FutureEither<PushMessage?> initialMessage() async => const Right(null);

  @override
  FutureEither<Unit> openSettings() async {
    try {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
      return const Right(unit);
    } on Object {
      return const Left(PushSettingsNotOpenedFailure(source: _source));
    }
  }
}
