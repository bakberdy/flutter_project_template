import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/get_request_detail_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'request_detail_bloc.freezed.dart';
part 'request_detail_event.dart';
part 'request_detail_state.dart';

/// One request opened (BRQ-02 S8 step 4): its status timeline, reply or
/// reason and the actions its state allows. Maps events to states and calls
/// one use case.
@injectable
class RequestDetailBloc extends Bloc<RequestDetailEvent, RequestDetailState> {
  RequestDetailBloc(@factoryParam this.requestId, this._detail)
    : super(const RequestDetailState()) {
    on<_Started>(_onStarted, transformer: restartable());
  }

  final String requestId;
  final GetRequestDetailUseCase _detail;

  Future<void> _onStarted(
    _Started event,
    Emitter<RequestDetailState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _detail(requestId);
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), failure: failure),
      ),
      (RequestDetail detail) => emit(
        RequestDetailState(status: const StateStatus.success(), detail: detail),
      ),
    );
  }
}
