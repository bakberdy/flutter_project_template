import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/features/phone_verification/domain/entities/phone_verification_check.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/check_phone_verified_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'phone_verification_requirement_bloc.freezed.dart';
part 'phone_verification_requirement_event.dart';
part 'phone_verification_requirement_state.dart';

/// The phone requirement of one action: a request checks the account, and
/// when the flow closes the user is loaded again so that the next request
/// sees the verified phone. A request made while the flow is open is ignored,
/// so every caller shares the one flow.
@injectable
class PhoneVerificationRequirementBloc
    extends
        Bloc<
          PhoneVerificationRequirementEvent,
          PhoneVerificationRequirementState
        > {
  PhoneVerificationRequirementBloc(this._check, this._refresh)
    : super(const PhoneVerificationRequirementState()) {
    on<PhoneVerificationRequested>(_onRequested, transformer: droppable());
    on<PhoneVerificationFlowClosed>(_onFlowClosed, transformer: sequential());
  }

  final CheckPhoneVerifiedUseCase _check;
  final RefreshCurrentUserUseCase _refresh;

  Future<void> _onRequested(
    PhoneVerificationRequested event,
    Emitter<PhoneVerificationRequirementState> emit,
  ) async {
    if (state.check == PhoneVerificationCheck.flowRequired) return;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        check: null,
      ),
    );
    final result = await _check(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (check) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          requests: state.requests + 1,
          check: check,
        ),
      ),
    );
  }

  Future<void> _onFlowClosed(
    PhoneVerificationFlowClosed event,
    Emitter<PhoneVerificationRequirementState> emit,
  ) async {
    final verified = event.verified;
    // The refreshed user is awaited, so the next request sees the phone.
    if (verified) await _refresh(CurrentUserRefresh.loadAndFollow);
    emit(
      state.copyWith(
        requests: state.requests + 1,
        check: verified
            ? PhoneVerificationCheck.verified
            : PhoneVerificationCheck.declined,
      ),
    );
  }
}
