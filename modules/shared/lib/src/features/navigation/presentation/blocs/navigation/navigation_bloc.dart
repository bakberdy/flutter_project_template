import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/navigation/client_main_tab.dart';
import 'package:shared/src/features/navigation/domain/entities/navigation_command.dart';

part 'navigation_bloc.freezed.dart';
part 'navigation_event.dart';
part 'navigation_state.dart';

/// Navigation and session commands that start outside a widget's own route:
/// a session change, a push message, a screen that ends the session; the main
/// tab a session start or a resumed action asks for; and the link that waits
/// until it may open.
///
/// Its handlers call no use case: each only passes the command on, in order,
/// to the one `NavigationListener` of the app, which runs it on the router or
/// hands it to the session. Navigation takes paths only, never route objects.
/// `SessionScope` creates it once and provides it above the app; it is never
/// a singleton.
@injectable
class NavigationBloc extends Bloc<NavigationEvent, NavigationState> {
  NavigationBloc() : super(const NavigationState()) {
    on<NavigationOpenPath>(
      (event, emit) => _send(
        emit,
        OpenPathCommand(
          event.path,
          includePrefixMatches: event.includePrefixMatches,
        ),
      ),
    );
    on<NavigationPushPath>(
      (event, emit) => _send(emit, PushPathCommand(event.path)),
    );
    on<NavigationLinkOpened>(
      (event, emit) => state.linksReady
          ? _send(emit, PushPathCommand(event.path))
          : emit(state.copyWith(heldLink: event.path)),
    );
    on<NavigationLinksReady>((event, emit) {
      final held = state.heldLink;
      emit(state.copyWith(linksReady: true, heldLink: null));
      if (held != null) _send(emit, PushPathCommand(held));
    });
    on<NavigationPop>(
      (event, emit) => _send(emit, PopCommand(result: event.result)),
    );
    on<NavigationAuthenticated>(
      (event, emit) => _send(emit, const AuthenticatedCommand()),
    );
    on<NavigationLoggedOut>(
      (event, emit) => _send(emit, const LoggedOutCommand()),
    );
    on<NavigationUserRefreshRequested>(
      (event, emit) => _send(emit, const RefreshUserCommand()),
    );
    on<NavigationAccountDeletionRequested>(
      (event, emit) =>
          _send(emit, AccountDeletionRequestedCommand(event.dueOn)),
    );
    on<NavigationTabRequested>(
      (event, emit) => emit(state.copyWith(requestedTab: event.tab)),
    );
    on<NavigationTabTaken>(
      (event, emit) => emit(state.copyWith(requestedTab: null)),
    );
  }

  /// Every command gets a new count, so two equal commands in a row are both
  /// seen by the listener.
  void _send(Emitter<NavigationState> emit, NavigationCommand command) => emit(
    state.copyWith(command: command, commandCount: state.commandCount + 1),
  );
}
