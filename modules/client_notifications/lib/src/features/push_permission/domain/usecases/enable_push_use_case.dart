import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/push_token_repository.dart';
import 'package:client_notifications/src/features/push_permission/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push_permission/domain/repositories/push_prompt_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Turn on" in the explanation: opens the OS permission dialog, then
/// registers this device's token with the answer, so a denied device still
/// gets its items in the center. The explanation counts as answered either
/// way. Returns what the center shows next: nothing, or the denied banner.
/// It never fails: whatever goes wrong shows nothing more.
@lazySingleton
class EnablePushUseCase extends UseCase<PushPrompt, NoParams> {
  EnablePushUseCase(this._push, this._store, this._tokens);

  final PushRepository _push;
  final PushPromptRepository _store;
  final PushTokenRepository _tokens;

  @override
  FutureEither<PushPrompt> call(NoParams params) async {
    // When the device cannot keep the answer or ask the OS, nothing more is
    // shown.
    final shown = await _store.markExplanationShown();
    if (shown.isLeft()) return const Right(PushPrompt.none);
    final asked = await _push.requestPermission();
    final permission = asked.fold<PushPermission?>((_) => null, (p) => p);
    if (permission == null) return const Right(PushPrompt.none);
    await _register();
    return Right(
      permission == PushPermission.denied ? PushPrompt.denied : PushPrompt.none,
    );
  }

  /// Registers this device's token with the permission the OS now reports;
  /// a device the user was never asked is not registered. The outcome is
  /// not shown: a failure leaves the center as it is.
  Future<void> _register() async {
    final permission = (await _push.permission()).toOption().toNullable();
    if (permission == null || permission == PushPermission.notAsked) return;
    final token = (await _push.token()).toOption().toNullable();
    if (token == null || token.isEmpty) return;
    await _tokens.register(token: token, permission: permission);
  }
}
