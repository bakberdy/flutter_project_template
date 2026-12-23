import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/support_contact/domain/entities/support_contact.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/get_support_contact_use_case.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/open_support_contact_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'support_contact_bloc.freezed.dart';
part 'support_contact_event.dart';
part 'support_contact_state.dart';

/// The way to reach support from the screens of a restricted account: knows
/// whether the app has a contact at all and opens it.
@injectable
class SupportContactBloc
    extends Bloc<SupportContactEvent, SupportContactState> {
  SupportContactBloc(this._get, this._open)
    : super(const SupportContactState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_ContactPressed>(_onContactPressed, transformer: droppable());
  }

  final GetSupportContactUseCase _get;
  final OpenSupportContactUseCase _open;

  Future<void> _onStarted(
    _Started event,
    Emitter<SupportContactState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _get(const NoParams());
    // Without a contact the entry stays hidden; that is no error to show.
    emit(
      result.fold(
        (_) => state.copyWith(status: const StateStatus.success()),
        (contact) => state.copyWith(
          status: const StateStatus.success(),
          contact: contact,
          contactButton: ButtonStatus.enabled,
        ),
      ),
    );
  }

  Future<void> _onContactPressed(
    _ContactPressed event,
    Emitter<SupportContactState> emit,
  ) async {
    emit(
      state.copyWith(
        status: const StateStatus.success(),
        contactButton: ButtonStatus.loading,
      ),
    );
    final result = await _open(const NoParams());
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: StateStatus.error(failure),
          contactButton: ButtonStatus.enabled,
        ),
        (_) => state.copyWith(contactButton: ButtonStatus.enabled),
      ),
    );
  }
}
