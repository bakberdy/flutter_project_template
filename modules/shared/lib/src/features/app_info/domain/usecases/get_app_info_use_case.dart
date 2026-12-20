import 'dart:async';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/features/app_info/domain/analytics/get_app_info_use_case_event.dart';
import 'package:shared/src/features/app_info/domain/repositories/device_info_repository.dart';

@LazySingleton()
class GetAppInfoUseCase extends UseCase<AppInfo, NoParams> {
  GetAppInfoUseCase(this._deviceInfoRepository);
  final DeviceInfoRepository _deviceInfoRepository;

  @override
  FutureEither<AppInfo> call(NoParams params) async {
    final result = await _deviceInfoRepository.getAppInfo();

    result.fold(
      (failure) => unawaited(
        Analytics.track(
          GetAppInfoUseCaseEvent.failure(
            properties: {
              if (failure case BackendFailure(:final message))
                AnalyticsPropertyKeys.failureMessage: message,
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
        ),
      ),
      (appInfo) => unawaited(
        Analytics.track(
          GetAppInfoUseCaseEvent.success(
            properties: {
              AnalyticsPropertyKeys.appVersion: appInfo.version,
              'build_number': appInfo.buildNumber,
            },
          ),
        ),
      ),
    );

    return result;
  }
}
