import 'package:shared/shared.dart';

/// A real [NavigationController] that also keeps every command it sent, in
/// order, so a test can check what a screen asked the shell to do. Nothing
/// runs the commands unless a `NavigationListener` is above the screen.
class RecordingNavigationController extends NavigationController {
  RecordingNavigationController() {
    commands.listen(_sent.add);
  }

  final List<NavigationCommand> _sent = [];

  /// The commands sent so far, oldest first.
  List<NavigationCommand> get sent => List.unmodifiable(_sent);
}
