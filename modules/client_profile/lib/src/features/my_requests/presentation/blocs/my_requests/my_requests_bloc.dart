import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_group_filter.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_item.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/get_requests_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'my_requests_bloc.freezed.dart';
part 'my_requests_event.dart';
part 'my_requests_state.dart';

/// My requests (BRQ-02 S8 steps 2 and 5, A17): the requests of the chip
/// Active or Completed, newest first. A load that fails keeps the last
/// loaded list of that chip and tells so, which the screen shows as an
/// offline note. Maps events to states and calls one use case.
@injectable
class MyRequestsBloc extends Bloc<MyRequestsEvent, MyRequestsState> {
  MyRequestsBloc(this._list) : super(const MyRequestsState()) {
    on<_Started>((event, emit) => _load(emit), transformer: restartable());
    on<_GroupChanged>(_onGroupChanged, transformer: restartable());
  }

  final GetRequestsUseCase _list;

  Future<void> _onGroupChanged(
    _GroupChanged event,
    Emitter<MyRequestsState> emit,
  ) {
    emit(state.copyWith(group: event.group, failure: null));
    return _load(emit);
  }

  Future<void> _load(Emitter<MyRequestsState> emit) async {
    final group = state.group;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _list(group);
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), failure: failure),
      ),
      (List<RequestItem> items) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          lists: {...state.lists, group: items},
          failure: null,
        ),
      ),
    );
  }
}
