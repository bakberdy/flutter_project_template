import 'package:client_test_support/src/client_chats/fake_chat_message.dart';

/// How the viewer stands to the event whose chat is opened (BRQ-09 4.2, R1):
/// only the organizer and a joined participant are members.
enum FakeChatRelation {
  organizer,
  going,
  pending,
  waitlisted,
  removed,
  none;

  /// Members read and write; everybody else gets `CHAT_MEMBERS_ONLY`.
  bool get isMember => this == organizer || this == going;
}

/// Where the event is in its life, as far as the chat tells (BRQ-09 4.6, A3,
/// R3): the chat is open until the event ended 7 days ago, or until 48 hours
/// after the cancellation.
enum FakeChatPhase {
  /// A draft or under-review event has no chat (`CHAT_NOT_FOUND`).
  draft,
  upcoming,
  started,

  /// Ended less than 7 days ago: still open.
  completed,

  /// Ended 7 days ago or more: read-only.
  closed,

  /// Cancelled less than 48 hours ago: still open, with the system line.
  cancelled,

  /// Cancelled 48 hours ago or more: read-only.
  cancelledClosed;

  bool get readOnly => this == closed || this == cancelledClosed;
}

/// One event chat of the fake server.
class FakeChat {
  FakeChat({
    required this.eventId,
    required this.title,
    required this.relation,
    required this.phase,
    this.organizerBlocked = false,
    this.unreadCount = 0,
  }) : chatId = 'chat-$eventId';

  final String chatId;
  final String eventId;
  final String title;

  /// Who the viewer is to the event.
  FakeChatRelation relation;
  FakeChatPhase phase;

  /// The viewer blocked the organizer (BRQ-09 A10).
  bool organizerBlocked;

  /// What `chats_get_chat_by_event` answers as the unread count.
  int unreadCount;
  String? lastReadMessageId;

  /// Oldest first.
  final List<FakeChatMessage> messages = [];

  /// Authors the viewer blocked: their messages are not returned (BR-023).
  final Set<String> blockedAuthors = {};

  /// Messages stored by a send, by the `Idempotency-Key`.
  final Map<String, FakeChatMessage> sentByKey = {};

  /// The contract's `ChatState`: `open` or `read_only`.
  String get state => phase.readOnly ? 'read_only' : 'open';

  DateTime? readOnlyAt;
}
