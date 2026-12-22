import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/usecases/sign_in_with_browser_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'browser_sign_in_bloc.freezed.dart';
part 'browser_sign_in_event.dart';
part 'browser_sign_in_state.dart';

/// The browser sign-in screen: "Sign in" and "Create account". While one runs,
/// or once it succeeded, neither can be pressed.
@keycloakSignIn
@injectable
class BrowserSignInBloc extends Bloc<BrowserSignInEvent, BrowserSignInState> {
  BrowserSignInBloc(this._signIn) : super(const BrowserSignInState()) {
    on<_Requested>(_onRequested, transformer: droppable());
  }

  final SignInWithBrowserUseCase _signIn;

  Future<void> _onRequested(
    _Requested event,
    Emitter<BrowserSignInState> emit,
  ) async {
    final register = event.mode == SignInMode.register;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        signInButton: register ? ButtonStatus.disabled : ButtonStatus.loading,
        registerButton: register ? ButtonStatus.loading : ButtonStatus.disabled,
      ),
    );
    final result = await _signIn(event.mode);
    result.fold(
      (failure) => emit(
        BrowserSignInState(
          // Closing the browser is not an error: the screen is as it was.
          status: failure is BrowserSignInCancelledFailure
              ? const StateStatus.initial()
              : StateStatus.error(failure),
        ),
      ),
      // The app closes the flow; the buttons stay disabled.
      (_) => emit(
        const BrowserSignInState(
          status: StateStatus.success(),
          signInButton: ButtonStatus.disabled,
          registerButton: ButtonStatus.disabled,
        ),
      ),
    );
  }
}
