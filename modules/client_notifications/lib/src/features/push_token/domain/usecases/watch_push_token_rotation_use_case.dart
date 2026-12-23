import 'dart:async';

import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/push_token_repository.dart';
import 'package:client_notifications/src/features/push_token/domain/usecases/push_watch_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Registers the new token each time the provider rotates it, while a user is
/// signed in. Emits whether it was stored.
@lazySingleton
class WatchPushTokenRotationUseCase
    implements ObservableUseCase<bool, PushWatchParams> {
  WatchPushTokenRotationUseCase(this._push, this._tokens);

  final PushRepository _push;
  final PushTokenRepository _tokens;

  @override
  StreamEither<bool> connect(PushWatchParams params) =>
      _push.tokenRefreshes.where((_) => params.signedIn()).asyncMap(_register);

  /// A rotated token is registered with the current OS permission; a
  /// device the user was never asked is not registered, and a failure is
  /// false.
  Future<Either<Failure, bool>> _register(Either<Failure, String> token) =>
      token.fold((failure) => Future.value(Left(failure)), (token) async {
        final permission = (await _push.permission()).toOption().toNullable();
        if (permission == null ||
            permission == PushPermission.notAsked ||
            token.isEmpty) {
          return const Right(false);
        }
        final result = await _tokens.register(
          token: token,
          permission: permission,
        );
        return Right(result.isRight());
      });

  // The listener's cancel releases the push stream.
  @override
  Future<void> disconnect() async {}
}
