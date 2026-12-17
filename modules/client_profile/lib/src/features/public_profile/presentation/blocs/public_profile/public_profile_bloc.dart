import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:client_profile/src/features/public_profile/domain/usecases/get_public_profile_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'public_profile_bloc.freezed.dart';
part 'public_profile_event.dart';
part 'public_profile_state.dart';

/// Another person's profile (BRQ-02 S1, S2, A1, A2, A13, AC1, AC2): maps
/// events to states and calls one use case. A second request while one runs
/// is dropped. A failure never leaves a stale profile on screen.
@injectable
class PublicProfileBloc extends Bloc<PublicProfileEvent, PublicProfileState> {
  PublicProfileBloc(@factoryParam this.userId, this._getPublicProfile)
    : super(const PublicProfileState()) {
    // `started` and `retried` load the same way and share one queue.
    on<PublicProfileEvent>(_onLoad, transformer: droppable());
  }

  /// The profile this bloc loads.
  final String userId;

  final GetPublicProfileUseCase _getPublicProfile;

  Future<void> _onLoad(
    PublicProfileEvent event,
    Emitter<PublicProfileState> emit,
  ) async {
    emit(
      PublicProfileState(
        status: const StateStatus.loading(),
        failure: state.failure,
      ),
    );
    final result = await _getPublicProfile(GetPublicProfileParams(userId));
    result.fold(
      (failure) => emit(
        PublicProfileState(
          status: StateStatus.error(failure),
          failure: failure,
        ),
      ),
      (profile) => emit(
        PublicProfileState(
          status: const StateStatus.success(),
          profile: profile,
        ),
      ),
    );
  }
}
