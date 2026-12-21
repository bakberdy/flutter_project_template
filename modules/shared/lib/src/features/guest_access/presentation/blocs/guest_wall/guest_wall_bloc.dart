import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/pending_intent.dart';
import 'package:shared/src/common/domain/usecases/save_pending_intent_use_case.dart';
import 'package:shared/src/common/navigation/sign_in_entry_x.dart';

part 'guest_wall_bloc.freezed.dart';
part 'guest_wall_event.dart';
part 'guest_wall_state.dart';

/// The state of one guest wall: it saves where the guest was heading before
/// the sign-in flow opens.
@injectable
class GuestWallBloc extends Bloc<GuestWallEvent, GuestWallState> {
  GuestWallBloc(this._save) : super(const GuestWallState()) {
    on<_SignInRequested>(_onSignInRequested);
  }

  final SavePendingIntentUseCase _save;

  /// A failed save never holds the flow back (the repository logs it), so the
  /// state is saved either way. A second request while one runs is ignored.
  Future<void> _onSignInRequested(
    _SignInRequested event,
    Emitter<GuestWallState> emit,
  ) async {
    if (state.status.isLoading) return;
    emit(GuestWallState(status: const StateStatus.loading(), mode: event.mode));
    await _save(event.destination);
    emit(GuestWallState(status: const StateStatus.success(), mode: event.mode));
  }
}
