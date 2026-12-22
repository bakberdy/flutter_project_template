import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/usecases/change_sign_in_detail_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'change_sign_in_detail_bloc.freezed.dart';
part 'change_sign_in_detail_event.dart';
part 'change_sign_in_detail_state.dart';

/// The page that sends a person to the browser to change the password or the
/// e-mail address.
@injectable
class ChangeSignInDetailBloc
    extends Bloc<ChangeSignInDetailEvent, ChangeSignInDetailState> {
  ChangeSignInDetailBloc(this._change)
    : super(const ChangeSignInDetailState()) {
    on<_Requested>(_onRequested, transformer: droppable());
  }

  final ChangeSignInDetailUseCase _change;

  Future<void> _onRequested(
    _Requested event,
    Emitter<ChangeSignInDetailState> emit,
  ) async {
    emit(
      const ChangeSignInDetailState(
        status: StateStatus.loading(),
        continueButton: ButtonStatus.loading,
      ),
    );
    final result = await _change(
      ChangeSignInDetailParams(detail: event.detail, userId: event.userId),
    );
    emit(
      ChangeSignInDetailState(
        status: result.fold(
          // Closing the browser is not an error: the page is as it was.
          (failure) => failure is BrowserSignInCancelledFailure
              ? const StateStatus.initial()
              : StateStatus.error(failure),
          (_) => const StateStatus.success(),
        ),
      ),
    );
  }
}
