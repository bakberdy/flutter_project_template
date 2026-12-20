import 'package:client_profile/src/features/profile_tab/domain/usecases/get_app_build_details_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'user_profile_bloc.freezed.dart';
part 'user_profile_event.dart';
part 'user_profile_state.dart';

/// The app build details shown under the profile tab.
@Injectable()
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc(this._getAppBuildDetails) : super(const UserProfileState()) {
    on<UserProfileStarted>(_onStarted);
  }

  final GetAppBuildDetailsUseCase _getAppBuildDetails;

  Future<void> _onStarted(
    UserProfileStarted event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));

    final result = await _getAppBuildDetails(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (details) => emit(
        state.copyWith(
          appInfo: details.appInfo,
          showAppBuildDetails: details.visible,
          status: const StateStatus.success(),
        ),
      ),
    );
  }
}
