import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// "Open settings" on the denied banner: the OS notification settings of
/// the app (BRQ-10 A1).
@lazySingleton
class OpenPushSettingsUseCase extends UseCase<void, NoParams> {
  OpenPushSettingsUseCase(this._gateway);

  final PushGateway _gateway;

  @override
  FutureEither<void> call(NoParams params) async =>
      (await _gateway.openSettings()).map((_) {});
}
