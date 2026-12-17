import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/usecases/push_watch_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The inline actions of pushes, with the screen each one opens, if any:
/// "Turn off" on a marketing push opens the notification settings with the
/// marketing consent checkbox.
@lazySingleton
class WatchPushActionsUseCase
    implements StreamUseCase<String, PushWatchParams> {
  WatchPushActionsUseCase(this._gateway);

  final PushGateway _gateway;

  @override
  StreamEither<String> connect(PushWatchParams params) => _gateway.actionTaps
      .map<Either<Failure, String>?>(
        (tap) => tap.fold<Either<Failure, String>?>(Left.new, (tap) {
          final path = _handle(tap);
          return path == null ? null : Right(path);
        }),
      )
      .where((result) => result != null)
      .cast<Either<Failure, String>>();

  // The listener's cancel releases the gateway stream.
  @override
  Future<void> disconnect() async {}

  String? _handle(PushActionTap tap) {
    switch (tap.action) {
      case PushAction.turnOffMarketing:
        return ClientNotificationsPaths.settings;
      case PushAction.unknown:
        return null;
    }
  }
}
