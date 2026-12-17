// The contract lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_plans/src/common/plans/data/api/plans_api.dart' as api;

/// How the viewer stands to an event of My events (BRQ-08 S1 step 1).
enum FakePlanRelation {
  /// Organizes the event.
  organizer,

  /// Joined (`going`), attendance not confirmed yet.
  going,

  /// Joined and confirmed attendance (BRQ-05): nothing left to confirm.
  confirmed,

  /// A join request waits for the organizer's approval.
  pending,

  /// On the waitlist.
  waitlisted,
}

/// One item of My events as the fake server returns it (BRQ-08 S1, 4.7).
///
/// Built directly from the wire fields; [FakePlanItem.of] plays the server's
/// rules for a [FakePlanRelation] and an event state (chat entry of BRQ-08
/// S1 step 3 and A10, next action of S1 step 1).
class FakePlanItem {
  const FakePlanItem({
    required this.eventId,
    required this.title,
    required this.startAt,
    this.endAt,
    this.state = 'published',
    this.role = 'participant',
    this.participationStatus,
    this.waitlistPosition,
    this.organizerCheckOff,
    this.nextAction = 'none',
    this.cancellationReason,
    this.placeName = 'Coffee Corner, Abay 10',
    this.chat,
  });

  /// Plays the server for a viewer in [relation] to an event in [state].
  ///
  /// The chat entry (BRQ-08 S1 step 3, A10; BRQ-09 4.2): only for the
  /// organizer and a joined participant, and only while the event is
  /// published, completed or cancelled; [chatReadOnly] is the closed chat
  /// (BRQ-09 R3) and carries no count. The next action: "I'm coming" for a
  /// joined participant who has not confirmed (BRQ-08 S2), none otherwise.
  factory FakePlanItem.of({
    required String eventId,
    required String title,
    required DateTime startAt,
    required FakePlanRelation relation,
    String state = 'published',
    int unread = 0,
    bool chatReadOnly = false,
    String? cancellationReason,
    String? organizerCheckOff,
    String? participationStatus,
    int? waitlistPosition,
    String nextAction = 'none',
  }) {
    final organizer = relation == FakePlanRelation.organizer;
    final joined =
        relation == FakePlanRelation.going ||
        relation == FakePlanRelation.confirmed;
    final chatState =
        state == 'published' || state == 'completed' || state == 'cancelled';
    final hasChat = (organizer || joined) && chatState;
    return FakePlanItem(
      eventId: eventId,
      title: title,
      startAt: startAt,
      endAt: startAt.add(const Duration(hours: 2)),
      state: state,
      role: organizer ? 'organizer' : 'participant',
      participationStatus: organizer
          ? null
          : participationStatus ??
                switch (relation) {
                  FakePlanRelation.pending => 'pending',
                  FakePlanRelation.waitlisted => 'waitlisted',
                  _ => 'going',
                },
      waitlistPosition: relation == FakePlanRelation.waitlisted
          ? waitlistPosition ?? 2
          : null,
      organizerCheckOff: organizerCheckOff,
      nextAction: nextAction != 'none'
          ? nextAction
          : relation == FakePlanRelation.going && state == 'published'
          ? 'confirm_attendance'
          : 'none',
      cancellationReason: cancellationReason,
      chat: hasChat ? (readOnly: chatReadOnly, unread: unread) : null,
    );
  }

  final String eventId;
  final String title;
  final DateTime startAt;
  final DateTime? endAt;

  /// `draft`, `under_review`, `published`, `hidden`, `cancelled`,
  /// `completed`.
  final String state;

  /// `participant` or `organizer`.
  final String role;

  /// `going`, `waitlisted`, `pending`, `attended`, `missed`, `unrecorded`;
  /// null for the organizer's items.
  final String? participationStatus;
  final int? waitlistPosition;

  /// `check_off_open`, `recorded`, `not_recorded` (BRQ-08 R2).
  final String? organizerCheckOff;

  /// `none`, `confirm_attendance`, `show_qr`, `scan_qr`, `check_off`.
  final String nextAction;
  final String? cancellationReason;
  final String? placeName;

  /// The chat entry; null when the item has none.
  final ({bool readOnly, int? unread})? chat;

  api.PlanItem toApi() => api.PlanItem(
    event: api.EventRef(
      eventId: eventId,
      title: title,
      type: const api.EventType('public'),
      state: api.EventState(state),
      startAt: startAt.toUtc(),
      endAt: (endAt ?? startAt.add(const Duration(hours: 2))).toUtc(),
    ),
    cover: null,
    placeName: placeName,
    role: api.PlanRole(role),
    participationStatus: switch (participationStatus) {
      final value? => api.PlanParticipationStatus(value),
      null => null,
    },
    waitlistPosition: waitlistPosition,
    organizerCheckOff: switch (organizerCheckOff) {
      final value? => api.PlanOrganizerCheckOff(value),
      null => null,
    },
    nextAction: api.PlanNextAction(nextAction),
    cancellationReason: cancellationReason,
    chat: switch (chat) {
      final entry? => api.PlanChatEntry(
        chatId: 'chat-$eventId',
        unreadCount: entry.readOnly ? null : entry.unread ?? 0,
        readOnly: entry.readOnly,
      ),
      null => null,
    },
  );
}
