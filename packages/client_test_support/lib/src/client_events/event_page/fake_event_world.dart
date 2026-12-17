import 'package:client_test_support/src/testing/client_viewer.dart';

/// How the signed-in viewer relates to a seeded event.
enum FakeEventRelation {
  /// Not a member; may join when the event allows it.
  none,

  /// The Organizer of the event.
  organizer,

  /// A participant (status `going`).
  going,

  /// A pending join request of an Approval event.
  pending,

  /// On the waitlist of a full Open event.
  waitlisted,
}

/// A person the fake server lists as a participant.
typedef FakeEventMember = ({String userId, String name});

/// An in-app invitation the viewer received for an event.
typedef FakeReceivedInvitation = ({
  String invitationId,
  String senderId,
  String senderName,
});

/// One event of the fake server, with the viewer's own relation to it.
///
/// Fields are mutable on purpose: a test seeds an event with
/// [FakeEventWorld.seedEvent] and then adjusts it. The server rules (who
/// sees what, which action is allowed) are played by the fakes that read it.
class FakeEvent {
  FakeEvent({
    required this.eventId,
    required this.startAt,
    this.title = 'Sunday hike to Kok-Zhailau',
    this.state = 'published',
    this.type = 'public',
    this.joinPolicy = 'open',
    this.capacity = 12,
    this.relation = FakeEventRelation.none,
    this.confirmed = false,
    this.confirmationReset = false,
    this.waitlistPosition = 2,
    this.isSaved = false,
    this.restrictionLabel,
    this.viewerMeetsRestriction = true,
    this.genderRestricted = false,
    this.reliabilityRestriction,
    this.blockedByOrganizer = false,
    this.hasJoinRight = false,
    this.returnReason,
    this.cancelReasonLabel,
    this.invitation,
    this.organizerName = 'Aida Nur',
    this.description = 'An easy hike with a picnic on top. Bring water.',
    this.locationAddress = 'Kok-Zhailau trail head, Almaty',
    this.meetingAddress = 'Medeu parking, gate 2',
    this.hasPlace = false,
    List<FakeEventMember>? others,
  }) : endAt = startAt.add(const Duration(hours: 3)),
       others =
           others ??
           const [
             (userId: 'u-2', name: 'Dana Seitkali'),
             (userId: 'u-3', name: 'Marat Omarov'),
             (userId: 'u-4', name: 'Lena Petrova'),
           ];

  final String eventId;
  String title;

  /// The contract's `state`: `draft`, `under_review`, `published`, `hidden`,
  /// `cancelled`, `completed`.
  String state;

  /// `public` or `private`.
  String type;

  /// `open` or `approval`.
  String joinPolicy;

  /// Seats, the Organizer included.
  int capacity;
  DateTime startAt;
  DateTime endAt;
  FakeEventRelation relation;

  /// The viewer's attendance confirmation is current.
  bool confirmed;

  /// The Organizer moved the event and the confirmation was reset (A8).
  bool confirmationReset;

  /// The viewer's place on the waitlist while [relation] is `waitlisted`.
  int waitlistPosition;

  /// People on the waitlist ahead of a viewer who joins it.
  int waitlistAhead = 0;
  bool isSaved;
  String? restrictionLabel;

  /// False: the viewer's age or gender does not meet [restrictionLabel].
  bool viewerMeetsRestriction;

  /// The restriction is on gender and the viewer has not declared one: the
  /// join asks `GENDER_NOT_DECLARED` first.
  bool genderRestricted;

  /// The viewer is under the reliability restriction (BRQ-05 A3, R10): a join
  /// becomes a request and the reason shows with "Appeal".
  ({String reason, bool appealable})? reliabilityRestriction;

  /// The Organizer blocked the viewer: the event does not exist for them.
  bool blockedByOrganizer;

  /// A private link or an invitation gave the viewer the right to join.
  bool hasJoinRight;
  String? returnReason;
  String? cancelReasonLabel;

  /// The invitation of this event the viewer holds.
  FakeReceivedInvitation? invitation;
  String organizerName;
  String? description;
  String locationAddress;
  String meetingAddress;
  bool hasPlace;

  /// Participants other than the Organizer and the viewer.
  List<FakeEventMember> others;

  bool get isPrivate => type == 'private';

  /// Whether the event started.
  bool startedAt(DateTime now) => !now.isBefore(startAt);

  /// People going, the viewer included, the Organizer excluded.
  int get joinedCount =>
      others.length + (relation == FakeEventRelation.going ? 1 : 0);

  /// The Organizer counts as a participant (D-4).
  bool get isFull => joinedCount + 1 >= capacity;
}

/// The events of the fake server: the state the event page, the
/// participation and the invitation fakes share, so a join on one is seen on
/// the next load of the page.
class FakeEventWorld {
  FakeEventWorld(this._session);

  final ClientViewerSession _session;
  final Map<String, FakeEvent> _events = {};

  /// The viewer's gender was declared (`users_update_own_profile`).
  bool genderDeclared = false;

  /// The genders the viewer declared, oldest first.
  final List<String> declaredGenders = [];

  /// The `Idempotency-Key` of every join request, oldest first.
  final List<String> joinKeys = [];

  /// The clock the fakes use; the viewer session's by default.
  DateTime now() => _session.now();

  /// The viewer now.
  ClientViewer get viewer => _session.viewer;

  /// Seeds an event and returns it. By default a Published, Open, public
  /// event three days away that the viewer may join.
  FakeEvent seedEvent({
    String eventId = 'e-1',
    DateTime? startAt,
    FakeEventRelation relation = FakeEventRelation.none,
    String state = 'published',
    String type = 'public',
    String joinPolicy = 'open',
    int capacity = 12,
    bool full = false,
    List<FakeEventMember>? others,
    String? restrictionLabel,
    bool viewerMeetsRestriction = true,
    String? returnReason,
    String? cancelReasonLabel,
    String title = 'Sunday hike to Kok-Zhailau',
  }) {
    final event = FakeEvent(
      eventId: eventId,
      startAt: startAt ?? now().add(const Duration(days: 3)),
      title: title,
      state: state,
      type: type,
      joinPolicy: joinPolicy,
      capacity: capacity,
      relation: relation,
      restrictionLabel: restrictionLabel,
      viewerMeetsRestriction: viewerMeetsRestriction,
      returnReason: returnReason,
      cancelReasonLabel: cancelReasonLabel,
      others: others,
    );
    if (full) event.capacity = event.joinedCount + 1;
    _events[eventId] = event;
    return event;
  }

  /// The seeded event, or null.
  FakeEvent? event(String eventId) => _events[eventId];

  /// Every seeded event.
  Iterable<FakeEvent> get events => _events.values;
}
