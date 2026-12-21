import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:client_notifications/src/features/push_token/domain/repositories/push_token_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Runs just before sign-out, while the session is valid: the backend forgets
/// this device's token and the device drops it. Best effort.
@lazySingleton
class UnregisterPushTokenUseCase extends UseCase<void, NoParams> {
  UnregisterPushTokenUseCase(this._push, this._tokens);

  final PushRepository _push;
  final PushTokenRepository _tokens;

  @override
  FutureEither<void> call(NoParams params) async {
    await _tokens.delete();
    // A token left on the device is replaced at the next sign-in.
    await _push.deleteToken();
    return const Right(null);
  }
}
