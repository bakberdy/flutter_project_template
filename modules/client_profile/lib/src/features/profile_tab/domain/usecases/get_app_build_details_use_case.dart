import 'package:client_profile/src/features/profile_tab/domain/entities/app_build_details.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The app's build, with whether its details are shown: only in debug
/// builds and in the development flavor.
@LazySingleton()
class GetAppBuildDetailsUseCase extends UseCase<AppBuildDetails, NoParams> {
  GetAppBuildDetailsUseCase(this._deviceInfo);

  final DeviceInfoRepository _deviceInfo;

  @override
  FutureEither<AppBuildDetails> call(NoParams params) async {
    final result = await _deviceInfo.getAppInfo();
    return result.map(
      (appInfo) => AppBuildDetails(
        appInfo: appInfo,
        visible: _isDebugBuild || Env.isDevelopment,
      ),
    );
  }

  /// Asserts run only in debug builds.
  static bool get _isDebugBuild {
    var debug = false;
    assert(debug = true, 'Only set in debug builds');
    return debug;
  }
}
