import 'package:equatable/equatable.dart';

/// How a load of the signed-in user stands, as a use case of the session is
/// told: the load has not ended, it ended with an answer, or it failed.
enum SessionUserLoad {
  /// Not loaded yet, or a load is running.
  pending,

  /// The last load ended with an answer: a user or a guest.
  loaded,

  /// The last load failed.
  failed,
}

/// Which account the person holds after a sign-in compared with the one whose
/// session ended.
enum SessionAccountChange {
  /// The same account signed in again.
  same,

  /// No user: the person is a guest.
  guest,

  /// Another account signed in.
  another,
}

/// What a report of the API layer means for the session: the next phase, and
/// how many times the user must load again (0 or 1).
typedef SessionReportAnswer = ({SessionPhase phase, int reloads});

/// What is true about the session of the app now. It is a phase, never a
/// command: the `SessionListener` runs what a phase calls for and reports the
/// answers, and the session use cases decide the next phase.
sealed class SessionPhase extends Equatable {
  const SessionPhase();

  /// Whether the session has ended and the stale user is still shown: the
  /// person may sign in again, whatever the account status is.
  bool get sessionEnded => false;

  @override
  List<Object?> get props => const [];
}

/// Nothing is going on.
final class SessionActive extends SessionPhase {
  const SessionActive();
}

/// The person signed in or registered and the user loads: [load] says where
/// that stands.
final class SessionStarting extends SessionPhase {
  const SessionStarting({this.load = SessionUserLoad.pending});

  final SessionUserLoad load;

  @override
  List<Object?> get props => [load];
}

/// The session expired: a "Sign in" dialog is open over the screen of
/// [staleUserId].
final class SessionExpiredPrompt extends SessionPhase {
  const SessionExpiredPrompt({required this.staleUserId});

  final String staleUserId;

  @override
  bool get sessionEnded => true;

  @override
  List<Object?> get props => [staleUserId];
}

/// The session was revoked: a popup tells the person, then guest mode.
final class SessionRevokedNotice extends SessionPhase {
  const SessionRevokedNotice({required this.staleUserId});

  final String staleUserId;

  @override
  bool get sessionEnded => true;

  @override
  List<Object?> get props => [staleUserId];
}

/// The person chose to sign in again: `/sign-in` is open over the screen of
/// [staleUserId]. [flowSeen] tells that the flow was on the root stack,
/// [pushEnded] that its push has ended (Back, or a refused push). After one of
/// them the flow is closed when it is not on the root stack after a frame.
final class SessionReSigningIn extends SessionPhase {
  const SessionReSigningIn({
    required this.staleUserId,
    this.flowSeen = false,
    this.pushEnded = false,
  });

  final String staleUserId;
  final bool flowSeen;
  final bool pushEnded;

  @override
  bool get sessionEnded => true;

  @override
  List<Object?> get props => [staleUserId, flowSeen, pushEnded];
}

/// The person signed in again and the user loads. [accountChange] is set once
/// the load ended: the flow then closes onto the same screen, or onto the
/// shell for another account.
final class SessionClosing extends SessionPhase {
  const SessionClosing({required this.staleUserId, this.accountChange});

  final String staleUserId;
  final SessionAccountChange? accountChange;

  @override
  bool get sessionEnded => true;

  @override
  List<Object?> get props => [staleUserId, accountChange];
}

/// The session ended for good and the stale user of [staleUserId] is still
/// there: it is forgotten once the shown user becomes a guest or another user.
final class SessionEndedSettling extends SessionPhase {
  const SessionEndedSettling({required this.staleUserId});

  final String staleUserId;

  @override
  bool get sessionEnded => true;

  @override
  List<Object?> get props => [staleUserId];
}

/// The account is pending deletion and the session is gone: the user loads as
/// a guest, who then sees the deletion notice. [userSettled] is true once the
/// guest is known; [dueOn] is when the account is erased, if known.
final class SessionDeletionNoticePending extends SessionPhase {
  const SessionDeletionNoticePending({this.dueOn, this.userSettled = false});

  final DateTime? dueOn;
  final bool userSettled;

  @override
  List<Object?> get props => [dueOn, userSettled];
}
