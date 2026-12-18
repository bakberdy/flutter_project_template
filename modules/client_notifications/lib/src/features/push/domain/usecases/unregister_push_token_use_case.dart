import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/repositories/push_token_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Runs just before sign-out, while the session is valid: the backend forgets
/// this device's token and the device drops it. Best effort.
@lazySingleton
class UnregisterPushTokenUseCase extends UseCase<void, NoParams> {
  UnregisterPushTokenUseCase(this._gateway, this._tokens);

  final PushGateway _gateway;
  final PushTokenRepository _tokens;

  @override
  FutureEither<void> call(NoParams params) async {
    await _tokens.delete();
    // A token left on the device is replaced at the next sign-in.
    await _gateway.deleteToken();
    return const Right(null);
  }
}
