import 'dart:async';

import 'package:client_auth/src/common/data/sample/sample_api_error.dart';
import 'package:dio/dio.dart';

/// The switches every sample data source of the module offers: a delay for
/// every call, and per operation a count, a hold and queued failures.
///
/// A sample names each of its operations (`<feature>.<method>`, for example
/// `auth.verify_sms_code`) and calls [enter] first thing in the method. A
/// developer or a test then slows the answers down, holds one to look at the
/// loading state, counts the requests a double tap sent, or makes the next
/// call fail:
///
/// ```dart
/// sample.behavior.hold(SampleAuthDataSource.verifySmsCodeOp);
/// sample.behavior.failNext(
///   SampleAuthDataSource.requestSmsCodeOp,
///   statusCode: 503,
///   errorCode: 'OTP_DELIVERY_FAILED',
/// );
/// ```
class SampleBehavior {
  /// How long every call takes before it answers.
  Duration delay = Duration.zero;

  final Map<String, int> _calls = {};
  final Map<String, Completer<void>> _holds = {};
  final Map<String, List<DioException>> _failures = {};

  /// Called by a sample at the start of [operation]: counts the call, waits
  /// for [delay] and while the operation is held, then throws the next
  /// queued failure.
  Future<void> enter(String operation) async {
    _calls[operation] = calls(operation) + 1;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final hold = _holds[operation];
    if (hold != null) await hold.future;
    final queued = _failures[operation];
    if (queued != null && queued.isNotEmpty) throw queued.removeAt(0);
  }

  /// How many times [operation] was requested.
  int calls(String operation) => _calls[operation] ?? 0;

  /// How many calls of every operation were requested, all together.
  int get totalCalls => _calls.values.fold(0, (sum, count) => sum + count);

  /// Keeps every call of [operation] waiting until [release].
  void hold(String operation) =>
      _holds.putIfAbsent(operation, Completer<void>.new);

  /// Lets the held calls of [operation] answer.
  void release(String operation) {
    final hold = _holds.remove(operation);
    if (hold != null && !hold.isCompleted) hold.complete();
  }

  /// Makes the next [times] calls of [operation] fail with the error
  /// envelope of [statusCode] and the stable [errorCode] the screens branch
  /// on.
  void failNext(
    String operation, {
    int statusCode = 500,
    String errorCode = 'INTERNAL_ERROR',
    int times = 1,
    DateTime? retryAt,
    int? attemptsLeft,
    DateTime? deletionDueOn,
  }) {
    for (var i = 0; i < times; i++) {
      _queue(
        operation,
        sampleApiError(
          path: '/sample/$operation',
          statusCode: statusCode,
          errorCode: errorCode,
          retryAt: retryAt,
          attemptsLeft: attemptsLeft,
          deletionDueOn: deletionDueOn,
        ),
      );
    }
  }

  /// Makes the next [times] calls of [operation] fail with no network.
  void failNextOffline(String operation, {int times = 1}) {
    for (var i = 0; i < times; i++) {
      _queue(operation, sampleOfflineError('/sample/$operation'));
    }
  }

  /// Makes the next [times] calls of [operation] fail with a timeout.
  void failNextTimeout(String operation, {int times = 1}) {
    for (var i = 0; i < times; i++) {
      _queue(operation, sampleTimeoutError('/sample/$operation'));
    }
  }

  void _queue(String operation, DioException error) =>
      _failures.putIfAbsent(operation, () => []).add(error);
}
