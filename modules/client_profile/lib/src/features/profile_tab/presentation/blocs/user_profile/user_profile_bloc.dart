import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'user_profile_bloc.freezed.dart';
part 'user_profile_event.dart';
part 'user_profile_state.dart';

/// The app build details shown under the profile tab.
@Injectable()
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc(this._getAppInfoUseCase) : super(const UserProfileState()) {
    on<UserProfileStarted>(_onStarted);
  }

  final GetAppInfoUseCase _getAppInfoUseCase;

  Future<void> _onStarted(
    UserProfileStarted event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));

    final result = await _getAppInfoUseCase(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (appInfo) => emit(
        state.copyWith(
          appInfo: appInfo,
          showAppBuildDetails: kDebugMode || Env.isDevelopment,
          status: const StateStatus.success(),
        ),
      ),
    );
  }
}
