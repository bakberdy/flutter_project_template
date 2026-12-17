import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/get_request_summary_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'requests_summary_bloc.freezed.dart';
part 'requests_summary_event.dart';
part 'requests_summary_state.dart';

/// The counter of the "My requests" row on the own profile (BRQ-02 S8
/// step 1, AC14). Maps events to states and calls one use case.
@injectable
class RequestsSummaryBloc
    extends Bloc<RequestsSummaryEvent, RequestsSummaryState> {
  RequestsSummaryBloc(this._summary) : super(const RequestsSummaryState()) {
    on<_Started>(_onStarted, transformer: restartable());
  }

  final GetRequestSummaryUseCase _summary;

  Future<void> _onStarted(
    _Started event,
    Emitter<RequestsSummaryState> emit,
  ) async {
    final result = await _summary(const NoParams());
    result.fold(
      (_) {},
      (count) => emit(state.copyWith(activeCount: count)),
    );
  }
}
