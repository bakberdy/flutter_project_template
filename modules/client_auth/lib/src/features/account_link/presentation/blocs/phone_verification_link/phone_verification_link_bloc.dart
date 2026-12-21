import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/account_link/domain/usecases/confirm_account_link_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'phone_verification_link_bloc.freezed.dart';
part 'phone_verification_link_event.dart';
part 'phone_verification_link_state.dart';

/// The account-link confirmation.
@injectable
class PhoneVerificationLinkBloc
    extends Bloc<PhoneVerificationLinkEvent, PhoneVerificationLinkState> {
  PhoneVerificationLinkBloc(
    this._confirmLink,
    @factoryParam PhoneLinkRequired link,
  ) : super(PhoneVerificationLinkState(link: link)) {
    on<_Confirmed>(_onConfirmed, transformer: droppable());
  }

  final ConfirmAccountLinkUseCase _confirmLink;

  Future<void> _onConfirmed(
    _Confirmed event,
    Emitter<PhoneVerificationLinkState> emit,
  ) async {
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        confirmButton: ButtonStatus.loading,
        cancelButton: ButtonStatus.disabled,
      ),
    );
    final result = await _confirmLink(state.link.linkToken);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          confirmButton: ButtonStatus.enabled,
          cancelButton: ButtonStatus.enabled,
        ),
      ),
      // The link token is used up: the flow ends.
      (_) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          confirmButton: ButtonStatus.disabled,
          cancelButton: ButtonStatus.disabled,
        ),
      ),
    );
  }
}
