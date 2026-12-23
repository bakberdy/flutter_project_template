import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:shared/src/features/pending_intent/domain/usecases/resolve_pending_intent_use_case.dart';

part 'pending_intent_bloc.freezed.dart';
part 'pending_intent_event.dart';
part 'pending_intent_state.dart';

/// The state of resuming what a signed-out person was about to do. Created
/// by its one widget (`PendingIntentListener`), never provided above it.
@injectable
class PendingIntentBloc extends Bloc<PendingIntentEvent, PendingIntentState> {
  PendingIntentBloc(this._resolve) : super(const PendingIntentState()) {
    on<_ResumeRequested>(_onResumeRequested);
  }

  final ResolvePendingIntentUseCase _resolve;

  Future<void> _onResumeRequested(
    _ResumeRequested event,
    Emitter<PendingIntentState> emit,
  ) async {
    emit(const PendingIntentState(status: StateStatus.loading()));
    final result = await _resolve(
      ResolvePendingIntentParams(
        user: event.user,
        actionTypes: event.actionTypes,
      ),
    );
    emit(
      result.fold(
        (failure) => PendingIntentState(status: StateStatus.error(failure)),
        (resolution) => PendingIntentState(
          status: const StateStatus.success(),
          resolution: resolution,
        ),
      ),
    );
  }
}
