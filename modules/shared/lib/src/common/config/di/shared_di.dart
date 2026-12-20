import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/config/di/shared_di.module.dart';

@InjectableInit.microPackage(ignoreUnregisteredTypes: [DeviceInfoService])
Future<void> configureSharedDependencies() async =>
    SharedPackageModule().init(GetItHelper(GetIt.instance));
