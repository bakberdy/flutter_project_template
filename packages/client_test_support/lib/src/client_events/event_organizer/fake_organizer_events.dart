import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';

/// One person on an event of the "server": a participant, a pending request
/// or a waitlist entry.
class FakeOrganizerPerson {
  FakeOrganizerPerson({
    required this.id,
    required this.name,
    this.confirmation = 'none',
    this.avatarUrl,
  });

  /// The participation id (roster, requests) or waitlist entry id.
  final String id;
  final String name;

  /// `confirmed`, `none` or `reset` (BRQ-05 S4).
  String confirmation;
  final String? avatarUrl;
}

/// An own event as the organizer endpoints see it.
class FakeOrganizerEvent {
  FakeOrganizerEvent({
    required this.id,
    required this.authorId,
    this.state = 'published',
    this.type = 'public',
    this.title = 'Sunday hike in Kok-Zhailau',
    this.description =
        'An easy hike with a picnic on top. Bring water and a warm jacket.',
    this.capacity = 10,
    this.joinPolicy = 'approval',
    this.categoryId = 'cat-outdoors',
    this.languages = const ['ru'],
    this.placeId,
    this.address = 'Kok-Zhailau, Almaty',
    this.latitude = 43.2,
    this.longitude = 77,
    this.restrictionGender,
    this.restrictionAgeMin,
    this.photoAltText,
    this.returnReason,
    DateTime? startAt,
    DateTime? endAt,
  }) : startAt = startAt ?? DateTime.now().toUtc().add(const Duration(days: 3)),
       endAt =
           endAt ??
           DateTime.now().toUtc().add(const Duration(days: 3, hours: 3));

  final String id;
  final String authorId;

  /// The wire state: `draft`, `under_review`, `published`, `hidden`,
  /// `cancelled`, `completed` (BRQ-04 4.6).
  String state;

  /// `public` or `private`.
  String type;
  String title;
  String description;
  int capacity;

  /// `open` or `approval`.
  String joinPolicy;
  String categoryId;
  List<String> languages;
  String? placeId;
  String address;
  double latitude;
  double longitude;
  String? restrictionGender;
  int? restrictionAgeMin;
  String? photoAltText;

  /// The moderator's reason of a return to draft (BRQ-04 A11).
  String? returnReason;
  DateTime startAt;
  DateTime endAt;

  /// The photos of the event: `(media id, url)`.
  final List<({String mediaId, String url})> photos = [];

  /// Joined participants, oldest first.
  final List<FakeOrganizerPerson> roster = [];

  /// Pending join requests (BRQ-05 S2).
  final List<FakeOrganizerPerson> requests = [];

  /// The waitlist in promotion order (BRQ-05 R4).
  final List<FakeOrganizerPerson> waitlist = [];

  /// Whether the start has passed.
  bool get started => !startAt.isAfter(DateTime.now().toUtc());

  /// Participants take every seat (BRQ-05 R2).
  bool get full => roster.length >= capacity;
}

/// The events the organizer fakes of `client_events` share: the edit,
/// cancel, publish, join request and roster data sources all read and write
/// them, so a publication shows in the editor and a cancellation closes the
/// requests, as the server would.
///
/// Registered under its own type: seed an event with [seed] from a test
/// (`sl<FakeOrganizerEvents>().seed(...)`).
class FakeOrganizerEvents {
  FakeOrganizerEvents(this._session);

  final ClientViewerSession _session;

  final Map<String, FakeOrganizerEvent> _events = {};
  int _nextId = 1;

  /// Every event created through the publish fake, oldest first.
  final List<FakeOrganizerEvent> created = [];

  /// Adds an event of the signed-in viewer (or of [authorId]).
  FakeOrganizerEvent seed({
    String id = 'e-1',
    String? authorId,
    String state = 'published',
    String type = 'public',
    String title = 'Sunday hike in Kok-Zhailau',
    int capacity = 10,
    String joinPolicy = 'approval',
    DateTime? startAt,
    DateTime? endAt,
    String? returnReason,
  }) {
    final event = FakeOrganizerEvent(
      id: id,
      authorId: authorId ?? _session.viewer.userId ?? 'user-1',
      state: state,
      type: type,
      title: title,
      capacity: capacity,
      joinPolicy: joinPolicy,
      startAt: startAt,
      endAt: endAt,
      returnReason: returnReason,
    );
    _events[id] = event;
    return event;
  }

  /// A new id for an event the publish fake creates.
  String newId() => 'created-${_nextId++}';

  void add(FakeOrganizerEvent event) {
    _events[event.id] = event;
    created.add(event);
  }

  FakeOrganizerEvent? find(String id) => _events[id];

  /// The event for the organizer of it only: a guest gets `UNAUTHORIZED`
  /// 401, an unknown event `EVENT_NOT_FOUND` 404 and another user `FORBIDDEN`
  /// 403 (BRQ-04 4.2, R12: the organizer's view is for the organizer).
  FakeOrganizerEvent requireOwn(
    String id, {
    required String path,
    required String method,
  }) {
    final viewer = _session.viewer;
    if (!viewer.isSignedIn) {
      throw fakeClientApiError(
        path: path,
        method: method,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    final event = _events[id];
    if (event == null) {
      throw fakeClientApiError(
        path: path,
        method: method,
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
      );
    }
    if (event.authorId != viewer.userId) {
      throw fakeClientApiError(
        path: path,
        method: method,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
    }
    return event;
  }
}
