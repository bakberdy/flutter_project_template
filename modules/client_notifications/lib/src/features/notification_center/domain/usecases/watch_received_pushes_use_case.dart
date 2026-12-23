import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Tells an open notification center that a push arrived while the app is
/// open, so it reloads its list.
@lazySingleton
class WatchReceivedPushesUseCase implements ObservableUseCase<Unit, NoParams> {
  const WatchReceivedPushesUseCase(this._push);

  final PushRepository _push;

  @override
  StreamEither<Unit> connect(NoParams params) => _push.foregroundMessages
      .where((message) => message.isRight())
      .map((_) => const Right(unit));

  // The listener's cancel releases the push stream.
  @override
  Future<void> disconnect() async {}
}
