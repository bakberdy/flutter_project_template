import 'package:client_test_support/src/client_chats/fake_chat.dart';
import 'package:client_test_support/src/client_chats/fake_chat_message.dart';
import 'package:client_test_support/src/client_chats/fake_chat_socket.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';

/// The chats of the fake server and the people in them. A test seeds a chat
/// with [seedChat], fills it with messages and, for the real-time path, makes
/// a member write while the chat is open ([incoming]).
///
/// The server rules live in `FakeChatRemoteDataSource`; this class holds the
/// state and pushes what a real server pushes into the [socket].
class FakeChatWorld {
  FakeChatWorld(this._session, this.socket);

  final ClientViewerSession _session;

  /// The socket the live frames travel on.
  final FakeChatSocket socket;

  final Map<String, FakeChat> _chats = {};
  int _nextMessage = 1;

  /// The time of the first message of a seeded chat; later ones follow a
  /// minute apart.
  DateTime clock = DateTime.utc(2026, 12, 1, 10);

  /// The signed-in viewer's id (own messages are written under it).
  String get viewerId => _session.viewer.userId ?? 'guest';

  ClientViewer get viewer => _session.viewer;

  /// Seeds the chat of event [eventId] as the viewer meets it: their
  /// [relation] to the event and the event's [phase]. A closed phase is
  /// read-only with `read_only_at` in the past.
  FakeChat seedChat({
    String eventId = 'e-1',
    String title = 'Board games night',
    FakeChatRelation relation = FakeChatRelation.going,
    FakeChatPhase phase = FakeChatPhase.upcoming,
    bool organizerBlocked = false,
    int unreadCount = 0,
  }) {
    final chat = FakeChat(
      eventId: eventId,
      title: title,
      relation: relation,
      phase: phase,
      organizerBlocked: organizerBlocked,
      unreadCount: unreadCount,
    )..readOnlyAt = _readOnlyAt(phase);
    _chats[eventId] = chat;
    if (phase == FakeChatPhase.cancelled ||
        phase == FakeChatPhase.cancelledClosed) {
      addSystemMessage(eventId, 'Event cancelled');
    }
    return chat;
  }

  DateTime? _readOnlyAt(FakeChatPhase phase) => switch (phase) {
    FakeChatPhase.draft => null,
    FakeChatPhase.upcoming ||
    FakeChatPhase.started ||
    FakeChatPhase.completed ||
    FakeChatPhase.cancelled => DateTime.utc(2026, 12, 20),
    FakeChatPhase.closed ||
    FakeChatPhase.cancelledClosed => DateTime.utc(2026, 11, 20),
  };

  FakeChat? chatOfEvent(String eventId) => _chats[eventId];

  FakeChat? chatById(String chatId) =>
      _chats.values.where((chat) => chat.chatId == chatId).firstOrNull;

  FakeChat chat([String eventId = 'e-1']) =>
      _chats[eventId] ?? (throw StateError('Chat of $eventId not seeded'));

  /// The unread count over every chat of the viewer (the badge).
  int get unreadTotal =>
      _chats.values.fold(0, (sum, chat) => sum + unreadOf(chat));

  /// A member's message, stored. The author defaults to another member.
  FakeChatMessage addMessage(
    String eventId,
    String text, {
    String? authorId = 'user-2',
    String authorName = 'Aizhan',
    bool organizer = false,
    DateTime? at,
  }) {
    final message = FakeChatMessage(
      id: 'm-${_nextMessage++}',
      createdAt: at ?? _tick(),
      authorId: authorId,
      authorName: authorName,
      authorIsOrganizer: organizer,
      text: text,
    );
    chat(eventId).messages.add(message);
    return message;
  }

  /// The viewer's own stored message.
  FakeChatMessage addOwnMessage(String eventId, String text) => addMessage(
    eventId,
    text,
    authorId: viewerId,
    authorName: 'Me',
    organizer: chat(eventId).relation == FakeChatRelation.organizer,
  );

  /// [count] messages of other members, one minute apart, oldest first.
  void addMessages(String eventId, int count, {String prefix = 'Message'}) {
    for (var i = 1; i <= count; i++) {
      addMessage(eventId, '$prefix $i');
    }
  }

  FakeChatMessage addSystemMessage(String eventId, String text) {
    final message = FakeChatMessage(
      id: 'm-${_nextMessage++}',
      createdAt: _tick(),
      kind: 'system',
      text: text,
    );
    (_chats[eventId] ??
            (throw StateError('Seed the chat before its system line')))
        .messages
        .add(message);
    return message;
  }

  DateTime _tick() {
    final now = clock;
    clock = clock.add(const Duration(minutes: 1));
    return now;
  }

  /// Another member writes while the chat is open: stored and pushed.
  FakeChatMessage incoming(
    String eventId,
    String text, {
    String authorId = 'user-2',
    String authorName = 'Aizhan',
    bool organizer = false,
  }) {
    final message = addMessage(
      eventId,
      text,
      authorId: authorId,
      authorName: authorName,
      organizer: organizer,
    );
    if (!chat(eventId).blockedAuthors.contains(authorId)) {
      socket.push({
        'type': 'message_created',
        'chat_id': chat(eventId).chatId,
        'message': message.toJson(viewerId),
      });
    }
    return message;
  }

  /// A moderator removes [messageId]; with [hidden] it is dropped for all
  /// (triage of an S1 report), otherwise it shows as removed (BRQ-09 A11).
  void moderate(String eventId, String messageId, {bool hidden = false}) {
    final chat = this.chat(eventId);
    final message = chat.messages.firstWhere((m) => m.id == messageId);
    if (hidden) {
      chat.messages.remove(message);
    } else {
      message.kind = 'removed_by_moderator';
    }
    socket.push({
      'type': 'message_removed',
      'chat_id': chat.chatId,
      'message_id': messageId,
      'visibility': hidden ? 'hidden' : 'removed',
    });
  }

  /// The chat becomes read-only (or open again) while it is open.
  void changeState(String eventId, {required bool readOnly}) {
    final chat = this.chat(eventId)
      ..phase = readOnly ? FakeChatPhase.closed : FakeChatPhase.completed;
    socket.push({
      'type': 'chat_state_changed',
      'chat_id': chat.chatId,
      'state': readOnly ? 'read_only' : 'open',
      'read_only_at': DateTime.utc(2026, 12, 8).toIso8601String(),
    });
  }

  /// The viewer left or was removed: the server ends the subscription.
  void revokeMembership(String eventId) {
    final chat = this.chat(eventId)..relation = FakeChatRelation.removed;
    socket.push({'type': 'membership_revoked', 'chat_id': chat.chatId});
  }

  /// The unread messages of [chat]: later ones of other, not blocked authors.
  int unreadOf(FakeChat chat) {
    final marker = chat.lastReadMessageId;
    final start = marker == null
        ? 0
        : chat.messages.indexWhere((m) => m.id == marker) + 1;
    return chat.messages
        .skip(start)
        .where(
          (m) =>
              m.kind == 'user' &&
              m.authorId != viewerId &&
              !chat.blockedAuthors.contains(m.authorId),
        )
        .length;
  }
}
