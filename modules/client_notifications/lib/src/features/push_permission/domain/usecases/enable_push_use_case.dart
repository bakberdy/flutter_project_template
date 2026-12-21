import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:client_notifications/src/features/push_permission/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push_permission/domain/repositories/push_prompt_repository.dart';
import 'package:client_notifications/src/features/push_token/domain/push_token_domain.dart';
import 'package:injectable/injectable.dart';

/// "Turn on" in the explanation: opens the OS permission dialog, then
/// registers this device's token with the answer, so a denied device still
/// gets its items in the center. The explanation counts as answered either
/// way. Returns what the center shows next: nothing, or the denied banner.
/// It never fails: whatever goes wrong shows nothing more.
@lazySingleton
class EnablePushUseCase {
  EnablePushUseCase(this._push, this._store, this._sync);

  final PushRepository _push;
  final PushPromptRepository _store;
  final SyncPushTokenUseCase _sync;

  Future<PushPrompt> call() async {
    // When the device cannot keep the answer or ask the OS, nothing more is
    // shown.
    final shown = await _store.markExplanationShown();
    if (shown.isLeft()) return PushPrompt.none;
    final asked = await _push.requestPermission();
    final permission = asked.fold<PushPermission?>((_) => null, (p) => p);
    if (permission == null) return PushPrompt.none;
    await _sync(const SyncPushTokenParams());
    return permission == PushPermission.denied
        ? PushPrompt.denied
        : PushPrompt.none;
  }
}
