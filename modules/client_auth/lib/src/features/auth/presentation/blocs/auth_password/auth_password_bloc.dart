import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_password_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'auth_password_bloc.freezed.dart';
part 'auth_password_event.dart';
part 'auth_password_state.dart';

/// The password step of the sign-in.
@injectable
class AuthPasswordBloc extends Bloc<AuthPasswordEvent, AuthPasswordState> {
  AuthPasswordBloc(this._signInWithPassword)
    : super(const AuthPasswordState()) {
    on<_Submitted>(_onSubmitted);
    on<_Edited>(_onEdited);
  }

  final SignInWithPasswordUseCase _signInWithPassword;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<AuthPasswordState> emit,
  ) async {
    // One sign-in per tap: ignored while signing in and once signed in.
    if (state.status.isLoading || state.status.isSuccess) return;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _signInWithPassword(event.credentials);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (outcome) => emit(
        state.copyWith(status: const StateStatus.success(), outcome: outcome),
      ),
    );
  }

  void _onEdited(_Edited event, Emitter<AuthPasswordState> emit) {
    if (state.status.isError) {
      emit(state.copyWith(status: const StateStatus.initial()));
    }
  }
}
