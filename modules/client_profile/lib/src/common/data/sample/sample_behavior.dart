import 'dart:async';

import 'package:client_profile/src/common/data/sample/sample_errors.dart';
import 'package:injectable/injectable.dart';

/// The switches of the sample data sources of this module: a delay, offline,
/// a failure for the next calls of an operation, and a hold that keeps an
/// operation waiting.
///
/// Every sample data source calls [enter] first thing in each operation, named
/// `<source>.<method>`, so one object steers them all. Tests and the
/// development menu of an app set the switches; the samples never change them.
@singleton
class SampleBehavior {
  /// How long every operation takes.
  Duration delay = Duration.zero;

  /// While true every operation fails like a device without a network.
  bool offline = false;

  final Map<String, int> _calls = {};
  final Map<String, Completer<void>> _holds = {};
  final Map<String, List<Exception>> _failures = {};

  /// Called by a sample at the start of [operation]: counts the call, waits
  /// for the delay and for a hold, then throws the offline error or the next
  /// failure queued for the operation.
  Future<void> enter(String operation) async {
    _calls[operation] = calls(operation) + 1;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final hold = _holds[operation];
    if (hold != null) await hold.future;
    if (offline) throw sampleOfflineError();
    final queued = _failures[operation];
    if (queued != null && queued.isNotEmpty) throw queued.removeAt(0);
  }

  /// How many times [operation] was requested.
  int calls(String operation) => _calls[operation] ?? 0;

  /// Makes the next [times] calls of [operation] throw [error], for example
  /// one from `sampleServerError`.
  void failNext(String operation, Exception error, {int times = 1}) {
    final queue = _failures.putIfAbsent(operation, () => []);
    for (var i = 0; i < times; i++) {
      queue.add(error);
    }
  }

  /// Keeps every call of [operation] waiting until [release].
  void hold(String operation) =>
      _holds.putIfAbsent(operation, Completer<void>.new);

  /// Lets the held calls of [operation] go on.
  void release(String operation) {
    final hold = _holds.remove(operation);
    if (hold != null && !hold.isCompleted) hold.complete();
  }

  /// Forgets counts, holds and queued failures; the delay and offline stay.
  void reset() {
    for (final hold in _holds.values) {
      if (!hold.isCompleted) hold.complete();
    }
    _holds.clear();
    _calls.clear();
    _failures.clear();
  }
}
