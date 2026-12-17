import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/commercial/domain/usecases/set_commercial_status_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'commercial_bloc.freezed.dart';
part 'commercial_event.dart';
part 'commercial_state.dart';

/// The "I organize commercially" switch (BRQ-02 S7, AC11). Maps events to
/// states and calls one use case. A second change while one is saved is
/// dropped.
@injectable
class CommercialBloc extends Bloc<CommercialEvent, CommercialState> {
  CommercialBloc(this._set) : super(const CommercialState()) {
    on<_Changed>(_onChanged, transformer: droppable());
  }

  final SetCommercialStatusUseCase _set;

  Future<void> _onChanged(
    _Changed event,
    Emitter<CommercialState> emit,
  ) async {
    emit(state.copyWith(saving: event.isCommercial));
    final result = await _set(event.isCommercial);
    result.fold(
      (failure) => emit(
        state.copyWith(
          saving: null,
          failure: failure,
          failureSerial: state.failureSerial + 1,
        ),
      ),
      (_) => emit(state.copyWith(saving: null)),
    );
  }
}
