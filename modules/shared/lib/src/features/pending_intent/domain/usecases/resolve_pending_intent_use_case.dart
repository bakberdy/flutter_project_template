import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/pending_intent.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/common/domain/entities/user_status.dart';
import 'package:shared/src/common/domain/repositories/pending_intent_repository.dart';
import 'package:shared/src/features/pending_intent/domain/entities/pending_resolution.dart';

/// The loaded [user] and the [actionTypes] the app knows how to run.
class ResolvePendingIntentParams extends Equatable {
  const ResolvePendingIntentParams({
    required this.user,
    required this.actionTypes,
  });

  final User user;
  final Set<String> actionTypes;

  @override
  List<Object?> get props => [user, actionTypes];
}

/// Takes the pending intent after sign-in or registration and decides what
/// happens: a destination opens, an
/// action of a known type is offered behind a prompt, anything
/// else (nothing, expired, unreadable, unknown type) is dropped. The intent
/// is removed when taken, so it is resolved once; cancelling the prompt
/// needs nothing more.
///
/// Eligibility lives here: a user who is not active (restricted, deletion)
/// resumes nothing and the intent is dropped; a user who has not finished
/// the profile data keeps it for the next resolve.
@lazySingleton
class ResolvePendingIntentUseCase
    extends UseCase<PendingResolution, ResolvePendingIntentParams> {
  ResolvePendingIntentUseCase(this._repository);

  final PendingIntentRepository _repository;

  @override
  FutureEither<PendingResolution> call(
    ResolvePendingIntentParams params,
  ) async {
    final user = params.user;
    if (user.status != UserStatus.active) {
      final cleared = await _repository.clear();
      return cleared.map((_) => const NoPendingResolution());
    }
    final taken = await _repository.take();
    return taken.map(
      (intent) => switch (intent) {
        PendingDestination() => OpenPendingDestination(intent),
        PendingAction() when params.actionTypes.contains(intent.type) =>
          ConfirmPendingAction(intent),
        _ => const NoPendingResolution(),
      },
    );
  }
}
