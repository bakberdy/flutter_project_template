import 'dart:async';

import 'package:injectable/injectable.dart';

/// Lets one operation at a time replace the tokens of the session.
///
/// A renewal spends the stored refresh token and saves the pair it gets for
/// it. A page in the browser (a changed password) also ends with a new pair,
/// and the server may refuse the stored one from that moment on: a renewal in
/// between would be refused and end a session that is fine. So each of them
/// runs in [run], from the read of the stored token to the save of the new
/// ones.
@lazySingleton
class SessionLock {
  /// Completes when the last action given so far has ended; null while none
  /// runs.
  Future<void>? _last;

  /// Runs [action] once every action given before has ended, whatever its
  /// outcome, and completes with its result.
  ///
  /// Keep it short, requests wait for it: nothing that waits for a person
  /// belongs in it. An action that calls [run] waits for itself for ever.
  Future<T> run<T>(Future<T> Function() action) async {
    final previous = _last;
    final ended = Completer<void>();
    _last = ended.future;
    try {
      if (previous != null) await previous;
      return await action();
    } finally {
      if (identical(_last, ended.future)) _last = null;
      ended.complete();
    }
  }
}
