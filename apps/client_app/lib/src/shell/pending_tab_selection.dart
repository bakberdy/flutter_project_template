import 'package:flutter/foundation.dart';
import 'package:shared/shared.dart';

/// The main tab a resumed pending destination asks the shell to select
/// (BRQ-01 S2, S11; Story 101.7, D4). The request stays until the shell
/// takes it, so it also works when the shell is rebuilt first.
class PendingTabSelection {
  final ValueNotifier<ClientMainTab?> _requested = ValueNotifier(null);

  /// The tab to select, or null when none is waiting.
  ValueListenable<ClientMainTab?> get requested => _requested;

  // ignore: use_setters_to_change_properties, a request is an action, `requested` is its listenable.
  void request(ClientMainTab tab) => _requested.value = tab;

  /// Returns the waiting tab and forgets it.
  ClientMainTab? take() {
    final tab = _requested.value;
    _requested.value = null;
    return tab;
  }

  void dispose() => _requested.dispose();
}
