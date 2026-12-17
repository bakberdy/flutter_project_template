import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/repositories/push_prompt_store.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Decides what the notification center shows about push, without asking
/// the OS anything (BRQ-10 S1 step 3, A1): the explanation while the user
/// was never asked, one banner while push is off in the OS, otherwise
/// nothing. Each is shown until the user answers it, never again after.
@lazySingleton
class GetPushPromptUseCase extends UseCase<PushPrompt, NoParams> {
  GetPushPromptUseCase(this._gateway, this._store);

  final PushGateway _gateway;
  final PushPromptStore _store;

  @override
  FutureEither<PushPrompt> call(NoParams params) async {
    // Whatever cannot be read shows nothing.
    final read = await _gateway.permission();
    final permission = read.fold<PushPermission?>((_) => null, (p) => p);
    if (permission == null || permission.allowsPush) {
      return const Right(PushPrompt.none);
    }
    if (permission == PushPermission.denied) {
      final dismissed = await _store.deniedBannerDismissed();
      return Right(
        dismissed.getOrElse(() => true) ? PushPrompt.none : PushPrompt.denied,
      );
    }
    final shown = await _store.explanationShown();
    return Right(
      shown.getOrElse(() => true) ? PushPrompt.none : PushPrompt.explain,
    );
  }
}
