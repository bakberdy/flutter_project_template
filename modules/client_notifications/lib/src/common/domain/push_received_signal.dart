import 'dart:async';

import 'package:injectable/injectable.dart';

/// Fires when a push arrives while the app is open, so an open notification
/// center reloads its list.
@lazySingleton
class PushReceivedSignal {
  final _received = StreamController<void>.broadcast(sync: true);

  /// An event for every push that arrives while the app is open.
  Stream<void> get received => _received.stream;

  void fire() => _received.add(null);

  @disposeMethod
  Future<void> dispose() => _received.close();
}
