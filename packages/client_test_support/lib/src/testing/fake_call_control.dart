import 'dart:async';

import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:core/core.dart' show FailureType;
import 'package:dio/dio.dart';

/// Lets a widget test hold, count and fail the calls of the fakes.
///
/// A fake data source names each of its operations (`<feature>.<method>`,
/// for example `notification_settings.load`) and calls [enter] first thing
/// in the method. A test then holds the answer to look at the screen while
/// the request is in flight, counts the requests a double tap sent, or makes
/// the next call fail:
///
/// ```dart
/// final calls = FakeCallControl.instance;
/// calls.hold(FakeNotificationSettingsRemoteDataSource.updateOp);
/// await tester.tap(submit);
/// await tester.pump();
/// // ... the button shows its loading state ...
/// calls.release(FakeNotificationSettingsRemoteDataSource.updateOp);
/// ```
///
/// One instance per test: `ClientFakeEnvironment.create` resets it.
class FakeCallControl {
  FakeCallControl._();

  static FakeCallControl instance = FakeCallControl._();

  /// Forgets every count, hold and queued failure.
  static void reset() {
    for (final hold in instance._holds.values) {
      if (!hold.isCompleted) hold.complete();
    }
    instance = FakeCallControl._();
  }

  final Map<String, int> _calls = {};
  final Map<String, Completer<void>> _holds = {};
  final Map<String, List<DioException>> _failures = {};

  /// Called with each operation the moment it is requested: a test reads
  /// here what the app would send with it (a header, for example).
  void Function(String operation)? onCall;

  /// Called by a fake at the start of [operation]: counts the call, waits
  /// while the operation is held, then throws the next queued failure.
  Future<void> enter(String operation) async {
    _calls[operation] = calls(operation) + 1;
    onCall?.call(operation);
    final hold = _holds[operation];
    if (hold != null) await hold.future;
    final queued = _failures[operation];
    if (queued != null && queued.isNotEmpty) throw queued.removeAt(0);
  }

  /// How many times [operation] was requested.
  int calls(String operation) => _calls[operation] ?? 0;

  /// How many calls of every operation were requested, all together: a test
  /// that asserts "nothing was sent" reads this instead of listing the
  /// operations it can think of.
  int get totalCalls => _calls.values.fold(0, (sum, count) => sum + count);

  /// Keeps every call of [operation] waiting until [release].
  void hold(String operation) =>
      _holds.putIfAbsent(operation, Completer<void>.new);

  /// Lets the held calls of [operation] answer.
  void release(String operation) {
    final hold = _holds.remove(operation);
    if (hold != null && !hold.isCompleted) hold.complete();
  }

  /// Makes the next [times] calls of [operation] fail like the generated
  /// client does for an error status: the backend error envelope with
  /// [statusCode] and the stable [errorCode] the screens branch on.
  void failNext(
    String operation, {
    int statusCode = 500,
    String errorCode = 'INTERNAL_ERROR',
    int times = 1,
    FailureType type = FailureType.snackbar,
    DateTime? retryAt,
    DateTime? blockedUntil,
    int? attemptsLeft,
    String? statusReason,
    String? appealCaseId,
    DateTime? deletionDueOn,
    List<({String field, String message})>? fieldErrors,
  }) {
    for (var i = 0; i < times; i++) {
      _queue(
        operation,
        fakeClientApiError(
          path: '/fake/$operation',
          statusCode: statusCode,
          errorCode: errorCode,
          type: type,
          retryAt: retryAt,
          blockedUntil: blockedUntil,
          attemptsLeft: attemptsLeft,
          statusReason: statusReason,
          appealCaseId: appealCaseId,
          deletionDueOn: deletionDueOn,
          fieldErrors: fieldErrors,
        ),
      );
    }
  }

  /// Makes the next [times] calls of [operation] fail with no network (a
  /// Dio connection error): the screen shows its offline state.
  void failNextOffline(String operation, {int times = 1}) {
    for (var i = 0; i < times; i++) {
      _queue(operation, fakeClientOfflineError(path: '/fake/$operation'));
    }
  }

  /// Makes the next [times] calls of [operation] fail with a timeout (a
  /// `TimeoutFailure` after the failure mapping).
  void failNextTimeout(String operation, {int times = 1}) {
    for (var i = 0; i < times; i++) {
      _queue(operation, fakeClientTimeoutError(path: '/fake/$operation'));
    }
  }

  /// Makes the next call of [operation] fail with [error], an exception you
  /// built yourself.
  void failNextWith(String operation, DioException error) =>
      _queue(operation, error);

  void _queue(String operation, DioException error) =>
      _failures.putIfAbsent(operation, () => []).add(error);
}
