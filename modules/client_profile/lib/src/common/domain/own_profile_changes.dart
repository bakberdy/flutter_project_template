import 'dart:async';

import 'package:injectable/injectable.dart';

/// Tells the own profile that something it shows changed (a saved edit,
/// later a new photo), so it loads again (Story 102.3, D2). A shared
/// contract of the features of this module, kept here so none of them
/// imports another.
@lazySingleton
class OwnProfileChanges {
  final StreamController<void> _controller = StreamController<void>.broadcast(
    sync: true,
  );

  /// One event per change.
  Stream<void> get stream => _controller.stream;

  void notify() {
    if (!_controller.isClosed) _controller.add(null);
  }
}
