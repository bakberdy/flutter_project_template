import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'own_profile_bloc.freezed.dart';
part 'own_profile_event.dart';
part 'own_profile_state.dart';

/// The own profile (BRQ-02 S1, S2, S3, S7, AC1, AC3):
/// maps events to states and calls
/// one use case. A second request while one runs is dropped, but a change of
/// the interface language (BRQ-14 AC2) never is: it discards a load that
/// started before it.
@injectable
class OwnProfileBloc extends Bloc<OwnProfileEvent, OwnProfileState> {
  OwnProfileBloc(this._getOwnProfile, OwnProfileChanges changes)
    : super(const OwnProfileState()) {
    // `started` and `retried` load the same way and share one queue.
    on<OwnProfileEvent>(
      _onLoad,
      transformer: (events, mapper) => droppable<OwnProfileEvent>().call(
        events.where((event) => event is! OwnProfileLanguageChanged),
        mapper,
      ),
    );
    on<OwnProfileLanguageChanged>((event, emit) {
      _generation++;
      return _onLoad(event, emit);
    }, transformer: restartable());
    // A saved edit loads the profile again (Story 102.3, D2).
    _changes = changes.stream.listen((_) {
      if (!isClosed) add(const OwnProfileEvent.retried());
    });
  }

  final GetOwnProfileUseCase _getOwnProfile;
  late final StreamSubscription<void> _changes;

  /// Counts the language changes: each makes a running load stale.
  int _generation = 0;

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }

  Future<void> _onLoad(
    OwnProfileEvent event,
    Emitter<OwnProfileState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final generation = _generation;
    final result = await _getOwnProfile(const NoParams());
    // The language changed meanwhile: its own load answers.
    if (generation != _generation) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), failure: failure),
      ),
      (profile) => emit(
        OwnProfileState(status: const StateStatus.success(), profile: profile),
      ),
    );
  }
}
