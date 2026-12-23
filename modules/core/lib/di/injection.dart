import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/session/session_refresher.dart';
import 'package:core/monitoring/initialize_core_monitoring.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:talker/talker.dart';

final sl = GetIt.instance;

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [ApiErrorInterpreter, SessionRefresher],
)
Future<void> configureCoreDependencies() async {
  initializeCoreMonitoring(sl<Talker>());
}
