import 'package:client_test_support/src/core/sample/sample_api_error_interpreter.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

/// Registers the [SampleApiErrorInterpreter] in the container for one test,
/// so an error answer in the sample envelope (see `SampleCalls.backendError`)
/// maps to its failure. Call it in `setUp`; the container is cleared after the
/// test.
Future<void> useSampleApiErrors() async {
  await sl.reset();
  sl.registerSingleton<ApiErrorInterpreter>(const SampleApiErrorInterpreter());
  addTearDown(sl.reset);
}
