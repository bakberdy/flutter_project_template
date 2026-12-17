// The contracts live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_chats/src/features/event_chat/data/datasources/chat_remote_data_source.dart';
import 'package:client_chats/src/features/event_chat/data/repositories/web_socket_chat_gateway.dart';
import 'package:client_test_support/src/client_chats/fake_chat_remote_data_source.dart';
import 'package:client_test_support/src/client_chats/fake_chat_socket.dart';
import 'package:client_test_support/src/client_chats/fake_chat_world.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'fake_chat.dart';
export 'fake_chat_message.dart';
export 'fake_chat_remote_data_source.dart';
export 'fake_chat_socket.dart';
export 'fake_chat_socket_link.dart';
export 'fake_chat_world.dart';

/// Registers the fakes of `client_chats`: the REST data source and the
/// server side of the one chat socket.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// The chats live in one [FakeChatWorld] (`sl<FakeChatWorld>()`): seed a
/// chat there and the REST fake answers it according to the viewer; the
/// real `WebSocketChatGateway` (live messages, catch-up, reconnect) runs on
/// the [FakeChatSocket] (`sl<FakeChatSocket>()`), which a test pushes
/// frames into. A send over the socket is not answered, so the gateway
/// falls back to REST at once (`ackTimeout` zero); nothing here uses a
/// timer.
///
/// Owned by the client_chats worker: edit only `lib/src/client_chats/**`.
Future<void> registerClientChatsFakes(GetIt sl) async {
  final socket = FakeChatSocket();
  final world = FakeChatWorld(sl<ClientViewerSession>(), socket);
  final remote = FakeChatRemoteDataSource(world);
  sl
    ..registerSingleton<FakeChatSocket>(socket)
    ..registerSingleton<FakeChatWorld>(world)
    ..registerSingleton<FakeChatRemoteDataSource>(remote);
  await registerFake<ChatRemoteDataSource>(sl, remote);
  await registerFake<WebSocketChatGateway>(
    sl,
    // The constructor for tests: the real gateway on the fake connector.
    // ignore: invalid_use_of_visible_for_testing_member
    WebSocketChatGateway.withConnector(
      socket.connect,
      refreshSession: () async => true,
      ackTimeout: Duration.zero,
    ),
  );
}
