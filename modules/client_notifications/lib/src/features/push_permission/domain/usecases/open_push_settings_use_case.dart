import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// "Open settings" on the denied banner: the OS notification settings of
/// the app.
@lazySingleton
class OpenPushSettingsUseCase extends UseCase<void, NoParams> {
  OpenPushSettingsUseCase(this._push);

  final PushRepository _push;

  @override
  FutureEither<void> call(NoParams params) async =>
      (await _push.openSettings()).map((_) {});
}
