import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the chats module that other modules open (BRQ-09).
abstract final class ClientChatsPaths {
  /// A root path: the chat of an event; a guest is sent to sign-in first.
  static const String chat = '/event-chat/:eventId';

  static String chatOf(String eventId) =>
      buildClientPath(chat, params: {'eventId': eventId});
}
