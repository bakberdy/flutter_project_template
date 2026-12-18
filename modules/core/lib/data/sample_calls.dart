import 'dart:async';

import 'package:core/api/models/api_exception.dart';
import 'package:core/api/models/api_response.dart';

/// The switches of a sample data source: a delay for every call, calls that
/// wait until released, and calls that fail.
///
/// A sample data source names each operation and calls [enter] first thing in
/// the method. A demo or a test then slows the answers down, holds one to look
/// at the loading state, counts the requests a double tap sent, or makes the
/// next call fail like a real backend would:
///
/// ```dart
/// final source = SampleThingDataSource();
/// source.calls.hold(SampleThingDataSource.loadOp);
/// // ... the screen shows its loading state ...
/// source.calls.release(SampleThingDataSource.loadOp);
/// source.calls.failNextOffline(SampleThingDataSource.loadOp);
/// ```
///
/// Failures are [ApiException]s, which the repositories map to failures with
/// `ExceptionX.toFailure`, so a screen shows the same offline, timeout and
/// backend states it would show for a real server (the app registers
/// `SampleApiErrorInterpreter` to read the backend ones).
class SampleCalls {
  /// Every call waits this long before it answers.
  Duration delay = Duration.zero;

  final Map<String, int> _calls = {};
  final Map<String, Completer<void>> _holds = {};
  final Map<String, List<ApiException>> _failures = {};

  /// Called by a sample at the start of [operation]: counts the call, waits
  /// for [delay] and while the operation is held, then throws the next queued
  /// failure.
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

  /// Lets every held call answer and forgets counts and queued failures.
  void reset() {
    for (final hold in _holds.values) {
      if (!hold.isCompleted) hold.complete();
    }
    _holds.clear();
    _calls.clear();
    _failures.clear();
    delay = Duration.zero;
  }

  /// Makes the next [times] calls of [operation] fail with no network.
  void failNextOffline(String operation, {int times = 1}) => _queue(
    operation,
    const ApiException(
      type: ApiExceptionType.connectionError,
      error: 'Network is unreachable',
    ),
    times,
  );

  /// Makes the next [times] calls of [operation] fail with a timeout.
  void failNextTimeout(String operation, {int times = 1}) => _queue(
    operation,
    const ApiException(type: ApiExceptionType.receiveTimeout),
    times,
  );

  /// Makes the next [times] calls of [operation] fail with an error answer:
  /// the envelope `SampleApiErrorInterpreter` reads, with [statusCode] and the
  /// stable [errorCode] a screen can branch on.
  void failNext(
    String operation, {
    int statusCode = 500,
    String errorCode = 'INTERNAL_ERROR',
    int times = 1,
    DateTime? retryAt,
    int? attemptsLeft,
    DateTime? deletionDueOn,
  }) => _queue(
    operation,
    backendError(
      statusCode: statusCode,
      errorCode: errorCode,
      retryAt: retryAt,
      attemptsLeft: attemptsLeft,
      deletionDueOn: deletionDueOn,
    ),
    times,
  );

  /// The exception a server error answer becomes: a sample throws it for a
  /// rule the real backend would enforce.
  static ApiException backendError({
    required int statusCode,
    required String errorCode,
    DateTime? retryAt,
    int? attemptsLeft,
    DateTime? deletionDueOn,
  }) => ApiException(
    type: ApiExceptionType.badResponse,
    response: ApiResponse<Map<String, Object?>>(
      statusCode: statusCode,
      data: {
        'message': errorCode,
        'code': statusCode,
        'details': {
          'statusCode': statusCode,
          'errorCode': errorCode,
          'type': 'snackbar',
          if (retryAt != null) 'retryAt': retryAt.toUtc().toIso8601String(),
          'attemptsLeft': ?attemptsLeft,
          if (deletionDueOn != null)
            'deletionDueOn': deletionDueOn.toUtc().toIso8601String(),
        },
      },
    ),
  );

  void _queue(String operation, ApiException error, int times) {
    final queue = _failures.putIfAbsent(operation, () => []);
    for (var i = 0; i < times; i++) {
      queue.add(error);
    }
  }
}
