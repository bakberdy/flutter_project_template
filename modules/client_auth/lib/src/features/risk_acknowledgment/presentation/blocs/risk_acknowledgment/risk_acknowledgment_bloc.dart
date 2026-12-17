import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/acknowledgment_document.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/accept_risk_acknowledgment_use_case.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/get_risk_acknowledgment_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'risk_acknowledgment_bloc.freezed.dart';
part 'risk_acknowledgment_event.dart';
part 'risk_acknowledgment_state.dart';

/// The risk acknowledgment screen (BRQ-01 S6): maps events to states and
/// calls one use case per event. The document versions are read when the
/// screen opens, so an outdated set is never sent; a refused set reloads
/// them. A second submit while one runs is dropped.
@injectable
class RiskAcknowledgmentBloc
    extends Bloc<RiskAcknowledgmentEvent, RiskAcknowledgmentState> {
  RiskAcknowledgmentBloc(
    @factoryParam this.kind,
    this._get,
    this._accept,
  ) : super(const RiskAcknowledgmentState()) {
    on<RiskAcknowledgmentStarted>(_onLoad, transformer: droppable());
    on<RiskAcknowledgmentRetried>(_onLoad, transformer: droppable());
    on<RiskAcknowledgmentCheckChanged>(
      (event, emit) => emit(state.copyWith(checked: event.checked)),
    );
    on<RiskAcknowledgmentSubmitted>(_onSubmit, transformer: droppable());
  }

  final AcknowledgmentKind kind;
  final GetRiskAcknowledgmentUseCase _get;
  final AcceptRiskAcknowledgmentUseCase _accept;

  Future<void> _onLoad(
    RiskAcknowledgmentEvent event,
    Emitter<RiskAcknowledgmentState> emit,
  ) async {
    // A retry keeps the error on screen; its Retry button shows the load.
    emit(
      state.loadStatus.isError
          ? state.copyWith(retrying: true)
          : state.copyWith(loadStatus: const StateStatus.loading()),
    );
    final result = await _get(kind);
    result.fold(
      (failure) => emit(
        state.copyWith(loadStatus: StateStatus.error(failure), retrying: false),
      ),
      (value) => emit(
        state.copyWith(
          loadStatus: const StateStatus.success(),
          retrying: false,
          documents: value.documents,
          // Already current: nothing to accept.
          accepted: value.isCurrent,
        ),
      ),
    );
  }

  Future<void> _onSubmit(
    RiskAcknowledgmentSubmitted event,
    Emitter<RiskAcknowledgmentState> emit,
  ) async {
    if (!state.checked) return;
    emit(state.copyWith(submitStatus: const StateStatus.loading()));
    final result = await _accept(
      AcceptRiskAcknowledgmentParams(kind: kind, documents: state.documents),
    );
    await result.fold<Future<void>>(
      (failure) async {
        emit(state.copyWith(submitStatus: StateStatus.error(failure)));
        if (failure.details?.errorCode == 'DOCUMENT_VERSION_NOT_CURRENT') {
          // A newer version exists: show it and ask again.
          emit(state.copyWith(checked: false));
          add(const RiskAcknowledgmentEvent.retried());
        }
      },
      (_) async => emit(
        state.copyWith(
          submitStatus: const StateStatus.success(),
          accepted: true,
        ),
      ),
    );
  }
}
