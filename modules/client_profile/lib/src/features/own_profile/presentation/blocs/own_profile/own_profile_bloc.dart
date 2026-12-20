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

/// The own profile: maps events to states and calls one use case. A second
/// request while one runs is dropped; a change announced by
/// [OwnProfileChanges] loads the profile again.
@injectable
class OwnProfileBloc extends Bloc<OwnProfileEvent, OwnProfileState> {
  OwnProfileBloc(this._getOwnProfile, OwnProfileChanges changes)
    : super(const OwnProfileState()) {
    // `started` and `retried` load the same way and share one queue.
    on<OwnProfileEvent>(_onLoad, transformer: droppable());
    _changes = changes.stream.listen((_) {
      if (!isClosed) add(const OwnProfileEvent.retried());
    });
  }

  final GetOwnProfileUseCase _getOwnProfile;
  late final StreamSubscription<void> _changes;

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }

  Future<void> _onLoad(
    OwnProfileEvent event,
    Emitter<OwnProfileState> emit,
  ) async {
    emit(
      switch (event) {
        OwnProfileStarted() => state.copyWith(
          status: const StateStatus.loading(),
        ),
        OwnProfileRetried() => state.copyWith(
          retryButton: ButtonStatus.loading,
        ),
      },
    );
    final result = await _getOwnProfile(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          retryButton: ButtonStatus.enabled,
        ),
      ),
      (profile) => emit(
        OwnProfileState(status: const StateStatus.success(), profile: profile),
      ),
    );
  }
}
