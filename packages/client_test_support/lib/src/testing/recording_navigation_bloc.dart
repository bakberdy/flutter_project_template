import 'package:bloc/bloc.dart';
import 'package:shared/shared.dart';

/// A real [NavigationBloc] that also keeps every command it sent, in order,
/// so a test can check what a screen asked the shell to do. Nothing runs the
/// commands unless a `NavigationListener` is above the screen.
class RecordingNavigationBloc extends NavigationBloc {
  final List<NavigationCommand> _sent = [];

  /// The commands sent so far, oldest first.
  List<NavigationCommand> get sent => List.unmodifiable(_sent);

  @override
  void onChange(Change<NavigationState> change) {
    super.onChange(change);
    final command = change.nextState.command;
    if (change.nextState.commandCount > change.currentState.commandCount &&
        command != null) {
      _sent.add(command);
    }
  }
}
