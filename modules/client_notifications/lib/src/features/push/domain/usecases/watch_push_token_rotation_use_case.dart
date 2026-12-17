import 'dart:async';

import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/usecases/push_watch_params.dart';
import 'package:client_notifications/src/features/push/domain/usecases/sync_push_token_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Registers the new token each time FCM rotates it, while a user is signed
/// in (contract: "when FCM rotates the token"). Emits whether it was stored.
@lazySingleton
class WatchPushTokenRotationUseCase
    implements StreamUseCase<bool, PushWatchParams> {
  WatchPushTokenRotationUseCase(this._gateway, this._sync);

  final PushGateway _gateway;
  final SyncPushTokenUseCase _sync;

  @override
  StreamEither<bool> connect(PushWatchParams params) => _gateway.tokenRefreshes
      .where((_) => params.signedIn())
      .asyncMap(_register);

  /// A rotated token is registered; a failure is false.
  Future<Either<Failure, bool>> _register(Either<Failure, String> token) =>
      token.fold(
        (failure) => Future.value(Left(failure)),
        (token) async => Right(
          (await _sync(SyncPushTokenParams(token: token))).getOrElse(
            () => false,
          ),
        ),
      );

  // The listener's cancel releases the gateway stream.
  @override
  Future<void> disconnect() async {}
}
