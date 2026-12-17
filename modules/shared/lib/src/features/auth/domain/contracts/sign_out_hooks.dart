import 'dart:async';

/// Work other modules run while the session is still valid, just before
/// this device signs out (for example removing the device's push token,
/// BRQ-10 4.7, Story 110.2). The profile module runs them; each hook is
/// best effort: a failure or a hook slower than [timeout] never blocks the
/// sign-out.
class SignOutHooks {
  SignOutHooks({this.timeout = const Duration(seconds: 5)});

  final Duration timeout;
  final List<Future<void> Function()> _hooks = [];

  void add(Future<void> Function() hook) => _hooks.add(hook);

  void remove(Future<void> Function() hook) => _hooks.remove(hook);

  /// Runs every hook at the same time and waits for all of them.
  Future<void> run() =>
      Future.wait([for (final hook in List.of(_hooks)) _runOne(hook)]);

  Future<void> _runOne(Future<void> Function() hook) async {
    try {
      await hook().timeout(timeout);
    } on Object {
      // Best effort: the server also drops the session's data on sign-out.
    }
  }
}
