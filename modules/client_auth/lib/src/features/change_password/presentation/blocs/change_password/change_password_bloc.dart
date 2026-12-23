import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_password/domain/usecases/change_password_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'change_password_bloc.freezed.dart';
part 'change_password_event.dart';
part 'change_password_state.dart';

/// The page that sends a person to the browser to change the password.
@injectable
class ChangePasswordBloc
    extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  ChangePasswordBloc(this._change) : super(const ChangePasswordState()) {
    on<_Requested>(_onRequested, transformer: droppable());
  }

  final ChangePasswordUseCase _change;

  Future<void> _onRequested(
    _Requested event,
    Emitter<ChangePasswordState> emit,
  ) async {
    emit(
      const ChangePasswordState(
        status: StateStatus.loading(),
        continueButton: ButtonStatus.loading,
      ),
    );
    final result = await _change(event.userId);
    emit(
      ChangePasswordState(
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
