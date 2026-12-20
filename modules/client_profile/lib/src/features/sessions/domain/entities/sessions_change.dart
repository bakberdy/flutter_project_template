import 'package:client_profile/src/features/sessions/domain/entities/session_list.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// The sessions after a revoke.
class SessionsChange extends Equatable {
  const SessionsChange({
    required this.sessions,
    this.signedOutThisDevice = false,
    this.failure,
  });

  final SessionList sessions;

  /// This device's own session was revoked: the user is signed out.
  final bool signedOutThisDevice;

  /// Why the revoke stopped part way; the sessions are the ones left.
  final Failure? failure;

  @override
  List<Object?> get props => [sessions, signedOutThisDevice, failure];
}
