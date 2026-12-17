/// How the event takes people (BRQ-05 join modes), as far as the scanner
/// tells them apart (BRQ-06 A2).
enum FakeJoinMode { open, approval, privateLink }

/// How a person stands to a seeded event.
enum FakeMembership { going, confirmed, pending, waitlisted }

/// One person of a seeded event (not the organizer).
class FakeAttendee {
  FakeAttendee({
    required this.userId,
    required this.name,
    this.membership = FakeMembership.going,
    Set<String>? methods,
  }) : methods = methods ?? <String>{};

  final String userId;
  final String name;
  final FakeMembership membership;

  /// The attendance record's methods (`qr`, `checkoff`, `moderator`); empty
  /// is "no record".
  final Set<String> methods;

  bool get isParticipant =>
      membership == FakeMembership.going ||
      membership == FakeMembership.confirmed;
}

/// An event the fake attendance server holds.
class FakeAttendanceEvent {
  FakeAttendanceEvent({
    required this.id,
    required this.organizerId,
    required this.startsAt,
    required this.endsAt,
    this.cancelled = false,
    this.joinMode = FakeJoinMode.open,
    this.capacity = 50,
    List<FakeAttendee>? attendees,
  }) : attendees = attendees ?? <FakeAttendee>[];

  final String id;
  final String organizerId;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool cancelled;
  final FakeJoinMode joinMode;
  final int capacity;
  final List<FakeAttendee> attendees;

  /// The only code the server accepts for this event.
  String get token => 'qr-token:$id';

  DateTime get qrFrom => startsAt.subtract(const Duration(hours: 1));
  DateTime get qrTo => endsAt.add(const Duration(hours: 2));
  DateTime get checkOffCloses => endsAt.add(const Duration(hours: 24));

  int get seatsTaken => attendees.where((a) => a.isParticipant).length + 1;
}
