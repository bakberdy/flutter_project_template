import 'package:client_notifications/src/features/push_permission/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push_permission/domain/repositories/push_prompt_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Not now" on the explanation or closing the denied banner: neither comes
/// back.
@lazySingleton
class DismissPushPromptUseCase extends UseCase<void, PushPrompt> {
  DismissPushPromptUseCase(this._store);

  final PushPromptRepository _store;

  @override
  FutureEither<void> call(PushPrompt params) async {
    // A failed write is not shown: the prompt may come back at the next
    // launch.
    switch (params) {
      case PushPrompt.explain:
        await _store.markExplanationShown();
      case PushPrompt.denied:
        await _store.markDeniedBannerDismissed();
      case PushPrompt.none:
        break;
    }
    return const Right(null);
  }
}
