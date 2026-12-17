import 'package:app_settings/app_settings.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/failures/push_unavailable_failure.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The [PushGateway] of a build without a push service. The FCM adapter
/// (`firebase_messaging`, Swift Package Manager on iOS) needs the Firebase
/// apps and the APNs key the founder has not supplied yet (config-todos M6;
/// Story 110.2 D1), so this one says honestly that push is unavailable: the
/// permission cannot be read or asked ([PushUnavailableFailure], so the
/// notification center shows no push prompt), there is no token (so nothing
/// is registered with the backend) and no push ever arrives. In-app
/// notifications in the center are unaffected. Opening the OS notification
/// settings still works.
@LazySingleton(as: PushGateway)
class UnavailablePushGateway implements PushGateway {
  static const _source = 'UnavailablePushGateway';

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
  StreamEither<PushActionTap> get actionTaps => const Stream.empty();

  @override
  FutureEither<PushMessage?> initialMessage() async => const Right(null);

  @override
  FutureEither<Unit> openSettings() async {
    try {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
      return const Right(unit);
    } on Object {
      return const Left(UnknownFailure(source: _source));
    }
  }
}
