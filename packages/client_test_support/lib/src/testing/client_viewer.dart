import 'package:equatable/equatable.dart';

/// The account states the app tells apart (contract `AccountStatus`, as far
/// as the clients act on it; story 101.6).
///
/// "Restricted" is not a state of its own in the code: a restricted account
/// is [suspended] or [banned] (`ClientViewer.isRestricted`).
enum ClientAccountStatus {
  active,
  suspended,
  banned,

  /// A deletion was requested and is pending; the account is deleted on
  /// `ClientViewer.deletionDueOn`.
  deletionPending,
  deleted,
}

/// Who looks at the screen: a guest, or a signed-in user in one account
/// state.
///
/// Set it with `ClientFakeEnvironment.create(viewer: ...)` or
/// `ClientFakeEnvironment.setViewer`. Values compare by content, so a
/// viewer can be a member of the `when` set of a `ShownWhen` row:
///
/// ```dart
/// const guest = ClientViewer.guest;
/// const member = ClientViewer.signedIn();
/// const unverified = ClientViewer.signedIn(phoneVerified: false);
/// final suspended = ClientViewer.suspended(reason: 'Spam');
/// ```
class ClientViewer extends Equatable {
  /// A signed-in user. By default an active account with a verified phone
  /// and both risk acknowledgments given.
  const ClientViewer.signedIn({
    this.userId = 'user-1',
    this.status = ClientAccountStatus.active,
    this.phoneVerified = true,
    this.participantRiskAcknowledged = true,
    this.organizerRiskAcknowledged = true,
    this.restrictionReason,
    this.blockedUntil,
    this.appealCaseId,
    this.deletionDueOn,
  }) : isSignedIn = true;

  const ClientViewer._guest()
    : isSignedIn = false,
      userId = null,
      status = ClientAccountStatus.active,
      phoneVerified = false,
      participantRiskAcknowledged = false,
      organizerRiskAcknowledged = false,
      restrictionReason = null,
      blockedUntil = null,
      appealCaseId = null,
      deletionDueOn = null;

  /// A suspended account: restricted until [blockedUntil], when given.
  const ClientViewer.suspended({
    String userId = 'user-1',
    String? reason,
    DateTime? blockedUntil,
    String? appealCaseId,
    bool phoneVerified = true,
  }) : this.signedIn(
         userId: userId,
         status: ClientAccountStatus.suspended,
         restrictionReason: reason,
         blockedUntil: blockedUntil,
         appealCaseId: appealCaseId,
         phoneVerified: phoneVerified,
       );

  /// A banned account.
  const ClientViewer.banned({
    String userId = 'user-1',
    String? reason,
    String? appealCaseId,
    bool phoneVerified = true,
  }) : this.signedIn(
         userId: userId,
         status: ClientAccountStatus.banned,
         restrictionReason: reason,
         appealCaseId: appealCaseId,
         phoneVerified: phoneVerified,
       );

  /// An account whose deletion is pending until [dueOn].
  const ClientViewer.deletionPending({
    required DateTime dueOn,
    String userId = 'user-1',
  }) : this.signedIn(
         userId: userId,
         status: ClientAccountStatus.deletionPending,
         deletionDueOn: dueOn,
       );

  /// A deleted account.
  const ClientViewer.deleted({String userId = 'user-1'})
    : this.signedIn(userId: userId, status: ClientAccountStatus.deleted);

  /// Nobody is signed in: no tokens, no current user.
  static const ClientViewer guest = ClientViewer._guest();

  /// False for a guest.
  final bool isSignedIn;

  /// The id of the signed-in user; null for a guest.
  final String? userId;

  final ClientAccountStatus status;

  /// Whether the phone is verified (`phone_verified` of `/v1/users/me`).
  final bool phoneVerified;

  /// Whether the risk acknowledgment before a first join was given.
  final bool participantRiskAcknowledged;

  /// Whether the risk acknowledgment before a first publication was given.
  final bool organizerRiskAcknowledged;

  /// The localized reason of a suspension or ban the holder keeps.
  final String? restrictionReason;

  /// End of a suspension.
  final DateTime? blockedUntil;

  /// The moderation decision a restricted user can appeal.
  final String? appealCaseId;

  /// When a pending deletion runs out.
  final DateTime? deletionDueOn;

  /// Suspended or banned.
  bool get isRestricted =>
      status == ClientAccountStatus.suspended ||
      status == ClientAccountStatus.banned;

  /// A short name for test descriptions.
  String get label {
    if (!isSignedIn) return 'guest';
    final parts = [
      status.name,
      if (!phoneVerified) 'phone not verified',
      if (!participantRiskAcknowledged) 'participant risk not acknowledged',
      if (!organizerRiskAcknowledged) 'organizer risk not acknowledged',
    ];
    return 'signed in (${parts.join(', ')})';
  }

  /// This viewer with some values changed; a guest stays a guest.
  ClientViewer copyWith({
    ClientAccountStatus? status,
    bool? phoneVerified,
    bool? participantRiskAcknowledged,
    bool? organizerRiskAcknowledged,
  }) => isSignedIn
      ? ClientViewer.signedIn(
          userId: userId ?? 'user-1',
          status: status ?? this.status,
          phoneVerified: phoneVerified ?? this.phoneVerified,
          participantRiskAcknowledged:
              participantRiskAcknowledged ?? this.participantRiskAcknowledged,
          organizerRiskAcknowledged:
              organizerRiskAcknowledged ?? this.organizerRiskAcknowledged,
          restrictionReason: restrictionReason,
          blockedUntil: blockedUntil,
          appealCaseId: appealCaseId,
          deletionDueOn: deletionDueOn,
        )
      : this;

  @override
  List<Object?> get props => [
    isSignedIn,
    userId,
    status,
    phoneVerified,
    participantRiskAcknowledged,
    organizerRiskAcknowledged,
    restrictionReason,
    blockedUntil,
    appealCaseId,
    deletionDueOn,
  ];

  @override
  String toString() => 'ClientViewer($label)';
}

/// The one mutable place the fakes read the viewer from. The environment
/// registers it in the container (`sl<ClientViewerSession>()`); a fake that
/// plays a server rule ("a guest gets 401") reads [viewer] when it answers.
class ClientViewerSession {
  ClientViewerSession(this.viewer);

  ClientViewer viewer;

  /// The clock fakes use for "now" (accepted at, created at).
  DateTime Function() now = DateTime.now;
}
