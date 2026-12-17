// The contract lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_chats/src/features/event_chat/data/datasources/chat_remote_data_source.dart';
import 'package:client_test_support/src/client_chats/fake_chat.dart';
import 'package:client_test_support/src/client_chats/fake_chat_message.dart';
import 'package:client_test_support/src/client_chats/fake_chat_world.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';

/// The `chats_*` operations (BRQ-09), playing the server's rules:
///
/// - a guest gets `UNAUTHORIZED` 401;
/// - no chat for the event (a draft, or never seeded): `CHAT_NOT_FOUND` 404;
/// - not the organizer or a joined participant: `CHAT_MEMBERS_ONLY` 403;
/// - history is newest first without `after_created_at` and oldest first
///   with it; authors the viewer blocked are left out;
/// - a send by a suspended or banned account: `ACCOUNT_SUSPENDED` /
///   `ACCOUNT_BANNED` 403 with `blocked_until` (the account can still read);
///   in a read-only chat `CHAT_READ_ONLY` 409; blank or over 2 000
///   characters `CHAT_MESSAGE_INVALID_LENGTH` 422; the same
///   `Idempotency-Key` answers the stored message (no second message).
///   The 10-a-minute rate limit is queued by a test with
///   `FakeCallControl.failNext(sendOp, statusCode: 429, errorCode:
///   'CHAT_RATE_LIMITED', retryAt: ...)`.
class FakeChatRemoteDataSource implements ChatRemoteDataSource {
  FakeChatRemoteDataSource(this._world);

  final FakeChatWorld _world;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getByEventOp = 'chats.get_by_event';
  static const listMessagesOp = 'chats.list_messages';
  static const sendMessageOp = 'chats.send_message';
  static const updateReadMarkerOp = 'chats.update_read_marker';
  static const getBadgeOp = 'chats.get_badge';

  ClientViewer get _viewer => _world.viewer;

  /// Every history request that reached the fake, in order: the latest page
  /// has neither `before` nor `after`, an older page has `before`, the
  /// catch-up after a (re)connect has `after`.
  final List<({DateTime? before, DateTime? after})> listRequests = [];

  void _requireSignedIn(String path, String method) {
    if (_viewer.isSignedIn) return;
    throw fakeClientApiError(
      path: path,
      method: method,
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  FakeChat _memberChat(String chatId, String method) {
    final path = '/v1/chats/$chatId';
    _requireSignedIn(path, method);
    final chat = _world.chatById(chatId);
    if (chat == null || chat.phase == FakeChatPhase.draft) {
      throw fakeClientApiError(
        path: path,
        method: method,
        statusCode: 404,
        errorCode: 'CHAT_NOT_FOUND',
      );
    }
    if (!chat.relation.isMember) {
      throw fakeClientApiError(
        path: path,
        method: method,
        statusCode: 403,
        errorCode: 'CHAT_MEMBERS_ONLY',
      );
    }
    return chat;
  }

  @override
  Future<DataMap> getByEvent(String eventId) async {
    await FakeCallControl.instance.enter(getByEventOp);
    final path = '/v1/chats/events/$eventId/chat';
    _requireSignedIn(path, 'GET');
    final chat = _world.chatOfEvent(eventId);
    if (chat == null || chat.phase == FakeChatPhase.draft) {
      throw fakeClientApiError(
        path: path,
        statusCode: 404,
        errorCode: 'CHAT_NOT_FOUND',
      );
    }
    final member = _memberChat(chat.chatId, 'GET');
    return {
      'chat_id': member.chatId,
      'event': {'event_id': member.eventId, 'title': member.title},
      'state': member.state,
      'read_only_at': member.readOnlyAt?.toUtc().toIso8601String(),
      'my_role': member.relation == FakeChatRelation.organizer
          ? 'organizer'
          : 'participant',
      'composer': {
        'can_write': !member.phase.readOnly,
        'block_reason': member.phase.readOnly ? 'chat_closed' : null,
        'max_length': 2000,
      },
      'organizer_blocked': member.organizerBlocked,
      'unread_count': member.unreadCount,
      'last_read_message_id': member.lastReadMessageId,
    };
  }

  @override
  Future<DataMap> listMessages(
    String chatId, {
    required int limit,
    DateTime? before,
    DateTime? after,
  }) async {
    await FakeCallControl.instance.enter(listMessagesOp);
    listRequests.add((before: before, after: after));
    final chat = _memberChat(chatId, 'GET');
    final visible = [
      for (final message in chat.messages)
        if (!chat.blockedAuthors.contains(message.authorId)) message,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final List<FakeChatMessage> page;
    bool hasNext;
    if (after != null) {
      final newer = visible.where((m) => m.createdAt.isAfter(after)).toList();
      page = newer.take(limit).toList();
      hasNext = newer.length > limit;
    } else {
      final older = before == null
          ? visible
          : visible.where((m) => m.createdAt.isBefore(before)).toList();
      final newestFirst = older.reversed.toList();
      page = newestFirst.take(limit).toList();
      hasNext = newestFirst.length > limit;
    }
    return {
      'items': [for (final message in page) message.toJson(_world.viewerId)],
      'pagination': {'has_next': hasNext},
    };
  }

  @override
  Future<DataMap> sendMessage(
    String chatId, {
    required String clientMessageId,
    required String text,
  }) async {
    await FakeCallControl.instance.enter(sendMessageOp);
    final path = '/v1/chats/$chatId/messages';
    _requireSignedIn(path, 'POST');
    if (_viewer.status == ClientAccountStatus.suspended ||
        _viewer.status == ClientAccountStatus.banned) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 403,
        errorCode: _viewer.status == ClientAccountStatus.banned
            ? 'ACCOUNT_BANNED'
            : 'ACCOUNT_SUSPENDED',
        blockedUntil: _viewer.blockedUntil,
      );
    }
    final chat = _memberChat(chatId, 'POST');
    final stored = chat.sentByKey[clientMessageId];
    if (stored != null) return {'message': stored.toJson(_world.viewerId)};
    if (chat.phase.readOnly) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'CHAT_READ_ONLY',
      );
    }
    final length = text.trim().length;
    if (length == 0 || length > 2000) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'CHAT_MESSAGE_INVALID_LENGTH',
      );
    }
    final message = _world.addOwnMessage(chat.eventId, text.trim());
    chat.sentByKey[clientMessageId] = message;
    return {'message': message.toJson(_world.viewerId)};
  }

  @override
  Future<DataMap> updateReadMarker(
    String chatId,
    String lastReadMessageId,
  ) async {
    await FakeCallControl.instance.enter(updateReadMarkerOp);
    final chat = _memberChat(chatId, 'PUT')
      ..lastReadMessageId = lastReadMessageId;
    chat.unreadCount = _world.unreadOf(chat);
    return {'unread_count': chat.unreadCount};
  }

  @override
  Future<DataMap> getBadge() async {
    await FakeCallControl.instance.enter(getBadgeOp);
    _requireSignedIn('/v1/plans/badge', 'GET');
    return {'unread_chat_messages': _world.unreadTotal};
  }
}
