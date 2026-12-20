import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/sign_in_with_provider_domain.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'auth_provider_bloc.freezed.dart';
part 'auth_provider_event.dart';
part 'auth_provider_state.dart';

/// "Continue with Apple / Google" on the phone screen: which
/// buttons the platform offers, and one provider sign-in at a time.
@injectable
class AuthProviderBloc extends Bloc<AuthProviderEvent, AuthProviderState> {
  AuthProviderBloc(this._signInWithProvider)
    : super(
        AuthProviderState(
          appleAvailable: _signInWithProvider.isAvailable(
            IdentityProvider.apple,
          ),
          googleAvailable: _signInWithProvider.isAvailable(
            IdentityProvider.google,
          ),
        ),
      ) {
    on<_AppleRequested>(_onAppleRequested);
    on<_GoogleRequested>(_onGoogleRequested);
    on<_FollowUpClosed>(_onFollowUpClosed);
  }

  final SignInWithProviderUseCase _signInWithProvider;

  Future<void> _onAppleRequested(
    _AppleRequested event,
    Emitter<AuthProviderState> emit,
  ) => _signIn(emit, IdentityProvider.apple);

  Future<void> _onGoogleRequested(
    _GoogleRequested event,
    Emitter<AuthProviderState> emit,
  ) => _signIn(emit, IdentityProvider.google);

  void _onFollowUpClosed(
    _FollowUpClosed event,
    Emitter<AuthProviderState> emit,
  ) => emit(state.copyWith(status: const StateStatus.initial(), outcome: null));

  Future<void> _signIn(
    Emitter<AuthProviderState> emit,
    IdentityProvider provider,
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
    final result = await _signInWithProvider(provider);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (outcome) => emit(
        state.copyWith(status: const StateStatus.success(), outcome: outcome),
      ),
    );
  }
}
