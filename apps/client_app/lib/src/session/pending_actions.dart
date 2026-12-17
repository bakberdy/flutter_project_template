import 'package:client_chats/client_chats.dart';
import 'package:client_events/client_events.dart';
import 'package:shared/shared.dart';

/// Registers what each pending action of a guest runs once they signed in
/// and confirmed it (BRQ-01 S2, Story 101.7, D5). Each module owns its
/// handlers; this lists them: `create_event` and `open_chat` open a page by
/// its path, `join` and `save` act on an event and open its page,
/// `join_private_link` opens the private link the guest came with and then
/// the event page.
void registerPendingActions(PendingActionRegistry registry) {
  registry
    ..register(PendingAction.createEventType, createEventPendingAction())
    ..register(PendingAction.joinEventType, joinEventPendingAction())
    ..register(PendingAction.saveEventType, saveEventPendingAction())
    ..register(PendingAction.openChatType, openChatPendingAction())
    ..register(
      PendingAction.joinPrivateLinkType,
      joinPrivateLinkPendingAction(),
    );
}
