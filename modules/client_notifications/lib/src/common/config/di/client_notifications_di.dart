import 'package:client_notifications/src/common/config/di/client_notifications_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
Future<void> configureClientNotificationsDependencies() async =>
    ClientNotificationsPackageModule().init(GetItHelper(GetIt.instance));
