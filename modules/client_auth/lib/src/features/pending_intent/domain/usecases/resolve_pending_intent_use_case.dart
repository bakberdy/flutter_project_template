import 'package:client_auth/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The loaded [user] and the handlers the app registered.
class ResolvePendingIntentParams extends Equatable {
  const ResolvePendingIntentParams({
    required this.user,
    required this.handlers,
  });

  final User user;
  final PendingActionRegistry handlers;

  @override
  List<Object?> get props => [user, handlers];
}

/// Takes the pending intent after sign-in or registration and decides what
/// happens (BRQ-01 S2, A5, AC4; Story 101.7, D4): a destination opens, an
/// action with a registered handler is offered behind a prompt, anything
/// else (nothing, expired, unreadable, no handler) is dropped. The intent
/// is removed when taken, so it is resolved once; cancelling the prompt
/// needs nothing more.
///
/// Eligibility lives here: a user who is not active (restricted, deletion)
/// resumes nothing and the intent is dropped; a user who has not finished
/// the profile data keeps it for the next resolve.
@lazySingleton
class ResolvePendingIntentUseCase
    extends UseCase<PendingResolution, ResolvePendingIntentParams> {
  ResolvePendingIntentUseCase(this._store);

  final PendingIntentStore _store;

  @override
  FutureEither<PendingResolution> call(
    ResolvePendingIntentParams params,
  ) async {
    final user = params.user;
    if (user.status != UserStatus.active) {
      final cleared = await _store.clear();
      return cleared.map((_) => const NoPendingResolution());
    }
    final taken = await _store.take();
    return taken.map(
      (intent) => switch (intent) {
        PendingDestination() => OpenPendingDestination(intent),
        PendingAction() when params.handlers.hasHandler(intent.type) =>
          ConfirmPendingAction(intent),
        _ => const NoPendingResolution(),
      },
    );
  }
}
