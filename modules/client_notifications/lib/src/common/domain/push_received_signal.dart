import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Fires when a push arrives while the app is open, so an open notification
/// center reloads its list (Story 110.2).
@lazySingleton
class PushReceivedSignal extends ChangeNotifier {
  void fire() => notifyListeners();
}
