import 'package:bloc_concurrency/bloc_concurrency.dart';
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
/// request while one runs is dropped.
@injectable
class OwnProfileBloc extends Bloc<OwnProfileEvent, OwnProfileState> {
  OwnProfileBloc(this._getOwnProfile) : super(const OwnProfileState()) {
    // `started` and `retried` load the same way and share one queue.
    on<OwnProfileEvent>(_onLoad, transformer: droppable());
  }

  final GetOwnProfileUseCase _getOwnProfile;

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
