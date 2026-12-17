import 'package:flutter/widgets.dart';
import 'package:shared/src/common/navigation/pending_intent.dart';

/// What the app does for one type of [PendingAction] once the guest has
/// signed in and confirmed it (BRQ-01 S2 step 5).
class PendingActionHandler {
  const PendingActionHandler({required this.label, required this.run});

  /// The localized name of the action for the prompt "Continue with
  /// <label>?". It must be a bare noun phrase that reads in that sentence in
  /// ru, kk and en (e.g. "joining the event"): no capital letter, no end
  /// punctuation, no verb of its own.
  final String Function(BuildContext context) label;

  /// Runs the action; a thrown error is reported to the user.
  final Future<void> Function(BuildContext context, PendingAction action) run;
}

/// Maps each [PendingAction.type] to its [PendingActionHandler]. Epics
/// 104-111 register their action types here; the client app owns the
/// registry and provides it with a `RepositoryProvider`.
class PendingActionRegistry {
  final Map<String, PendingActionHandler> _handlers = {};

  /// Registers [handler] for [type]; a later registration of the same type
  /// replaces it.
  void register(String type, PendingActionHandler handler) =>
      _handlers[type] = handler;

  /// The handler of [type], or null when none is registered.
  PendingActionHandler? handlerFor(String type) => _handlers[type];

  bool hasHandler(String type) => _handlers.containsKey(type);
}
