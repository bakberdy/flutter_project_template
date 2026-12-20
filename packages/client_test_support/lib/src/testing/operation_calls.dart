import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The call switches of one operation: a sample's own, or the shared ones of
/// the fakes.
class OperationCalls {
  OperationCalls(this._sample);

  final SampleCalls? _sample;

  int calls(String operation) =>
      _sample?.calls(operation) ?? FakeCallControl.instance.calls(operation);

  void hold(String operation) {
    final sample = _sample;
    if (sample != null) {
      sample.hold(operation);
    } else {
      FakeCallControl.instance.hold(operation);
    }
  }

  void release(String operation) {
    final sample = _sample;
    if (sample != null) {
      sample.release(operation);
    } else {
      FakeCallControl.instance.release(operation);
    }
  }

  void failNext(
    String operation, {
    required int statusCode,
    required String errorCode,
  }) {
    final sample = _sample;
    if (sample != null) {
      sample.failNext(operation, statusCode: statusCode, errorCode: errorCode);
    } else {
      FakeCallControl.instance.failNext(
        operation,
        statusCode: statusCode,
        errorCode: errorCode,
      );
    }
  }
}
