import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_apple_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'auth_provider_bloc.freezed.dart';
part 'auth_provider_event.dart';
part 'auth_provider_state.dart';

/// "Continue with Apple / Google" on the phone screen (BRQ-01 S4): which
/// buttons the platform offers, and one provider sign-in at a time.
@injectable
class AuthProviderBloc extends Bloc<AuthProviderEvent, AuthProviderState> {
  AuthProviderBloc(this._signInWithApple, this._signInWithGoogle)
    : super(
        AuthProviderState(
          appleAvailable: _signInWithApple.isAvailable,
          googleAvailable: _signInWithGoogle.isAvailable,
        ),
      ) {
    on<_AppleRequested>(_onAppleRequested);
    on<_GoogleRequested>(_onGoogleRequested);
    on<_FollowUpClosed>(_onFollowUpClosed);
  }

  final SignInWithAppleUseCase _signInWithApple;
  final SignInWithGoogleUseCase _signInWithGoogle;

  Future<void> _onAppleRequested(
    _AppleRequested event,
    Emitter<AuthProviderState> emit,
  ) => _signIn(emit, IdentityProvider.apple, _signInWithApple.call);

  Future<void> _onGoogleRequested(
    _GoogleRequested event,
    Emitter<AuthProviderState> emit,
  ) => _signIn(emit, IdentityProvider.google, _signInWithGoogle.call);

  void _onFollowUpClosed(
    _FollowUpClosed event,
    Emitter<AuthProviderState> emit,
  ) => emit(state.copyWith(status: const StateStatus.initial(), outcome: null));

  Future<void> _signIn(
    Emitter<AuthProviderState> emit,
    IdentityProvider provider,
    FutureEither<SignInOutcome> Function(NoParams) useCase,
  ) async {
    // One sign-in at a time; a finished one closes the flow.
    if (state.status.isLoading || state.status.isSuccess) return;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        provider: provider,
        outcome: null,
      ),
    );
    final result = await useCase(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (outcome) => emit(
        state.copyWith(status: const StateStatus.success(), outcome: outcome),
      ),
    );
  }
}
