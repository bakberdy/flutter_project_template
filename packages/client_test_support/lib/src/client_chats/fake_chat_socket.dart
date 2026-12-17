// The contract lives in the module's src/.
// ignore_for_file: implementation_imports

import 'dart:async';

import 'package:client_chats/src/features/event_chat/data/datasources/chat_socket_link.dart';
import 'package:client_test_support/src/client_chats/fake_chat_socket_link.dart';

/// The server side of the one chat socket (`GET /v1/chats/ws`): the real
/// `WebSocketChatGateway` runs on it, so subscriptions, the catch-up and the
/// reconnect are the production code's.
///
/// A test pushes frames into the open socket ([push]) and breaks it
/// ([drop], [closeWith], [goOffline]); it never uses a timer: a connect while
/// [online] is false waits until [goOnline] (the gateway's backoff timer is
/// its own, pump past it).
class FakeChatSocket {
  /// False: connect attempts wait, as with no network.
  bool online = true;

  /// How many connections the client opened.
  int connects = 0;

  FakeChatSocketLink? _link;
  final List<Completer<ChatSocketLink>> _waiting = [];

  /// The open socket, null when none.
  FakeChatSocketLink? get link {
    final current = _link;
    return current != null && current.isOpen ? current : null;
  }

  bool get isConnected => link != null;

  /// The chats the client subscribed to on the open socket.
  Set<String> get subscribedChats => {
    for (final frame in link?.sent ?? const <Map<String, Object?>>[])
      if (frame['type'] == 'subscribe') '${frame['chat_id']}',
  };

  /// The connector the gateway opens the socket with.
  Future<ChatSocketLink> connect() {
    if (!online) {
      final waiting = Completer<ChatSocketLink>();
      _waiting.add(waiting);
      return waiting.future;
    }
    return Future.value(_open());
  }

  FakeChatSocketLink _open() {
    connects += 1;
    final link = FakeChatSocketLink()..emit(const {'type': 'ready'});
    return _link = link;
  }

  /// A server frame into the open socket (none open: dropped).
  void push(Map<String, Object?> frame) => link?.emit(frame);

  /// The network breaks: the client reconnects after its backoff.
  void drop() => link?.end();

  /// The server closes the socket with [code] (4401, 4403).
  void closeWith(int code) => link?.end(code: code);

  /// No network: the socket breaks and no connect succeeds.
  void goOffline() {
    online = false;
    drop();
  }

  /// The network is back: waiting connects succeed.
  void goOnline() {
    online = true;
    final waiting = List.of(_waiting);
    _waiting.clear();
    for (final connect in waiting) {
      connect.complete(_open());
    }
  }
}
