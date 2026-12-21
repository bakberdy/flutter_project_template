import 'package:client_home/src/common/config/di/client_home_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
Future<void> configureClientHomeDependencies() async =>
    ClientHomePackageModule().init(GetItHelper(GetIt.instance));
