import 'dart:async';

import 'package:client_profile/src/features/profile/presentation/blocs/user/user_bloc.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// How long the phone verification gate waits for the user to load.
const settledUserTimeout = Duration(seconds: 5);

/// The user of [bloc] once it is not loading (Story 101.4, D5): a signed-in
/// user is not taken for a guest while the first refresh runs, and a
/// verified phone is seen right after the flow closes.
///
/// With [refresh] a new refresh is requested first and its result awaited.
/// After [timeout] the current value is used.
Future<User?> settledUser(
  UserBloc bloc, {
  bool refresh = false,
  Duration timeout = settledUserTimeout,
}) async {
  if (!refresh) {
    final state = bloc.state;
    if (!state.status.isLoading && !state.status.isInitial) return state.user;
  }
  final settled = bloc.stream.firstWhere(
    (state) => !state.status.isLoading && !state.status.isInitial,
    // The bloc closed before it settled.
    orElse: () => bloc.state,
  );
  if (refresh) bloc.add(const UserEvent.refreshUser());
  try {
    return (await settled.timeout(timeout)).user;
  } on TimeoutException {
    return bloc.state.user;
  }
}

/// Reloads the user of [bloc] and returns the state that load ends with, or
/// null when the bloc closes first. It waits for as long as the load runs:
/// `UserBloc` ends every load within 10 seconds, so there is no limit here.
///
/// A load that was already running is cancelled by the new request, but it may
/// still end in the turn before the bloc handles that request. The wait takes
/// a settled state as its own only after it has seen its load start: a
/// loading state, or one turn of the event loop with the bloc still loading
/// (a state equal to the one before is not emitted again).
Future<UserState?> refreshedUserState(UserBloc bloc) {
  final done = Completer<UserState?>();
  var started = !bloc.state.status.isLoading;
  late final StreamSubscription<UserState> subscription;
  subscription = bloc.stream.listen(
    (state) {
      if (state.status.isLoading) {
        started = true;
      } else if (started && !state.status.isInitial && !done.isCompleted) {
        done.complete(state);
      }
    },
    onDone: () {
      if (!done.isCompleted) done.complete(null);
    },
  );
  // A bloc that was settled before the request announces its own loading
  // state; one that was loading may not, so the first turn decides.
  final wasLoading = bloc.state.status.isLoading;
  bloc.add(const UserEvent.refreshUser());
  if (wasLoading) {
    unawaited(
      Future<void>(() {
        if (bloc.state.status.isLoading) started = true;
      }),
    );
  }
  return done.future.whenComplete(subscription.cancel);
}
