// The contract lives in the module's src/.
// ignore_for_file: implementation_imports

import 'dart:async';
import 'dart:convert';

import 'package:client_chats/src/features/event_chat/data/datasources/chat_socket_link.dart';

/// One open fake socket: the frames a test pushes, and the client frames it
/// answers like the server does (`subscribe` is answered by `subscribed`).
///
/// A `send_message` frame is not answered: the gateway then sends over REST
/// with the same key (the fake REST source plays the server's rules).
class FakeChatSocketLink implements ChatSocketLink {
  final StreamController<Object?> _frames = StreamController<Object?>();

  /// The client frames received, decoded.
  final List<Map<String, Object?>> sent = [];

  int? _closeCode;

  @override
  Stream<Object?> get frames => _frames.stream;

  @override
  int? get closeCode => _closeCode;

  bool get isOpen => !_frames.isClosed;

  /// Delivers a server frame to the client.
  void emit(Map<String, Object?> frame) {
    if (!_frames.isClosed) _frames.add(jsonEncode(frame));
  }

  /// The server (or the network) ends the socket; [code] is the close code,
  /// null for a connection lost without a close frame.
  void end({int? code}) {
    _closeCode = code;
    if (!_frames.isClosed) unawaited(_frames.close());
  }

  @override
  void send(String text) {
    final frame = (jsonDecode(text) as Map).cast<String, Object?>();
    sent.add(frame);
    if (frame['type'] == 'subscribe') {
      emit({
        'type': 'subscribed',
        'request_id': frame['request_id'],
        'chat_id': frame['chat_id'],
      });
    }
  }

  @override
  Future<void> close() async {
    if (!_frames.isClosed) await _frames.close();
  }
}
