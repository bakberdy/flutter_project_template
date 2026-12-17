import 'dart:async';

import 'package:shared/shared.dart';

/// [PhoneVerificationGate] of the client app (Story 101.4, D5): reads the
/// current user, and opens the phone verification by path
/// (`ClientAuthPaths.phoneVerification`) when its phone is not verified yet.
/// Calls made while the flow is open share its result. A failing push
/// completes with false and leaves the gate usable.
class ClientPhoneVerificationGate implements PhoneVerificationGate {
  ClientPhoneVerificationGate({
    required this._currentUser,
    required this._openPath,
  });

  /// The signed-in user once it has loaded (a refresh may be running).
  final Future<User?> Function() _currentUser;

  /// Pushes a path on the root router and completes with the screen's result
  /// (null when it was closed).
  final Future<bool?> Function(String path) _openPath;
  Completer<bool>? _pending;

  @override
  Future<bool> ensureVerified() async {
    final pending = _pending;
    if (pending != null) return pending.future;
    final user = await _currentUser();
    // A guest meets the auth wall first (Story 101.7), not this gate.
    if (user == null) return false;
    if (user.isVerified) return true;
    // Another call may have opened the flow while the user loaded.
    if (_pending case final other?) return other.future;
    final completer = _pending = Completer<bool>();
    void complete({required bool verified}) {
      if (_pending == completer) _pending = null;
      if (!completer.isCompleted) completer.complete(verified);
    }

    unawaited(_open(complete));
    return completer.future;
  }

  Future<void> _open(void Function({required bool verified}) complete) async {
    try {
      final verified = await _openPath(ClientAuthPaths.phoneVerification);
      complete(verified: verified ?? false);
    } on Object {
      // The push failed: not verified, the gate stays usable.
      complete(verified: false);
    }
  }
}
