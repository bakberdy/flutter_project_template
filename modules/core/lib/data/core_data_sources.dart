import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/session/session_refresher.dart';

/// The interfaces `core` expects the app to implement and register. The app
/// checks at start that each one is registered (see
/// `ensureRemoteDataSourcesRegistered`).
const coreRemoteDataSources = <Type>[ApiErrorInterpreter, SessionRefresher];
