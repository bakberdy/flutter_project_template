import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push_permission/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push_permission/domain/repositories/push_prompt_store.dart';
import 'package:injectable/injectable.dart';

/// Decides what the notification center shows about push, without asking
/// the OS anything: the explanation while the user
/// was never asked, one banner while push is off in the OS, otherwise
/// nothing. Each is shown until the user answers it, never again after.
/// Whatever cannot be read shows nothing, so it never fails.
@lazySingleton
class GetPushPromptUseCase {
  GetPushPromptUseCase(this._gateway, this._store);

  final PushGateway _gateway;
  final PushPromptStore _store;

  Future<PushPrompt> call() async {
    final read = await _gateway.permission();
    final permission = read.fold<PushPermission?>((_) => null, (p) => p);
    if (permission == null || permission.allowsPush) {
      return PushPrompt.none;
    }
    if (permission == PushPermission.denied) {
      final dismissed = await _store.deniedBannerDismissed();
      return dismissed.getOrElse(() => true)
          ? PushPrompt.none
          : PushPrompt.denied;
    }
    final shown = await _store.explanationShown();
    return shown.getOrElse(() => true) ? PushPrompt.none : PushPrompt.explain;
  }
}
