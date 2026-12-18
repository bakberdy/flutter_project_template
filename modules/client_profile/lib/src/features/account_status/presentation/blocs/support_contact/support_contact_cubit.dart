import 'package:client_profile/src/common/domain/support_contact.dart';
import 'package:client_profile/src/features/account_status/domain/usecases/get_support_contact_use_case.dart';
import 'package:client_profile/src/features/account_status/domain/usecases/open_support_contact_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'support_contact_cubit.freezed.dart';
part 'support_contact_state.dart';

/// The way to reach support from the screens of a restricted account: knows
/// whether the app has a contact at all and opens it.
@injectable
class SupportContactCubit extends Cubit<SupportContactState> {
  SupportContactCubit(this._get, this._open)
    : super(const SupportContactState());

  final GetSupportContactUseCase _get;
  final OpenSupportContactUseCase _open;

  /// Reads the configured contact.
  Future<void> load() async {
    final result = await _get(const NoParams());
    result.fold(
      (_) {},
      (contact) => emit(state.copyWith(contact: contact)),
    );
  }

  /// Opens the contact; a failure is told once through the state.
  Future<void> open() async {
    final result = await _open(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          failure: failure,
          failureSerial: state.failureSerial + 1,
        ),
      ),
      (_) {},
    );
  }
}
