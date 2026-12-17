import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/usecases/confirm_account_link_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'phone_verification_link_bloc.freezed.dart';
part 'phone_verification_link_event.dart';
part 'phone_verification_link_state.dart';

/// The account-link confirmation (BRQ-01 A12, AC8, Story 101.4 D6).
@injectable
class PhoneVerificationLinkBloc
    extends Bloc<PhoneVerificationLinkEvent, PhoneVerificationLinkState> {
  PhoneVerificationLinkBloc(
    this._confirmLink,
    @factoryParam PhoneLinkRequired link,
  ) : super(PhoneVerificationLinkState(link: link)) {
    on<_Confirmed>(_onConfirmed);
  }

  final ConfirmAccountLinkUseCase _confirmLink;

  Future<void> _onConfirmed(
    _Confirmed event,
    Emitter<PhoneVerificationLinkState> emit,
  ) async {
    if (state.status.isLoading || state.status.isSuccess) return;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _confirmLink(state.link.linkToken);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (_) => emit(state.copyWith(status: const StateStatus.success())),
    );
  }
}
