import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/failures/get_app_info_failure.dart';
import 'package:shared/src/common/domain/failures/get_device_info_failure.dart';
import 'package:shared/src/features/app_info/domain/repositories/device_info_repository.dart';

@LazySingleton(as: DeviceInfoRepository)
class DeviceInfoRepositoryImpl implements DeviceInfoRepository {
  DeviceInfoRepositoryImpl(this._deviceInfoService);
  final DeviceInfoService _deviceInfoService;

  @override
  FutureEither<AppDeviceInfo> getDeviceInfo() async {
    try {
      final deviceInfo = await _deviceInfoService.getDeviceInfo();
      return Right(deviceInfo);
    } on Exception {
      return const Left(
        GetDeviceInfoFailure(
          source: 'DeviceInfoRepository.getDeviceInfo',
        ),
      );
    }
  }

  @override
  FutureEither<AppInfo> getAppInfo() async {
    try {
      final appInfo = await _deviceInfoService.getAppInfo();
      return Right(appInfo);
    } on Exception {
      return const Left(
        GetAppInfoFailure(
          source: 'DeviceInfoRepository.getAppInfo',
        ),
      );
    }
  }
}
