import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/session/session_refresher.dart';

/// The interfaces `core` expects an app to implement. The template registers a
/// sample of each, so a production build refuses to start until the app
/// replaces them (see `ensureNoSampleDataInProduction`).
const coreRemoteDataSources = <Type>[ApiErrorInterpreter, SessionRefresher];
