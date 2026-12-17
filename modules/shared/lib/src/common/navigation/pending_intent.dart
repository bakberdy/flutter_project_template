import 'package:equatable/equatable.dart';
import 'package:shared/src/common/navigation/client_main_tab.dart';

/// What a guest was about to do when the registration wall or ⊕ sent them
/// to sign-in (BRQ-01 S2, S11, R4, A5): exactly one destination or action,
/// resumed after sign-in or registration.
sealed class PendingIntent extends Equatable {
  const PendingIntent();

  @override
  List<Object?> get props => const [];
}

/// A screen the guest was heading to; it is opened without a prompt.
sealed class PendingDestination extends PendingIntent {
  const PendingDestination();

  /// A main tab, e.g. the one whose registration wall was tapped.
  const factory PendingDestination.tab(ClientMainTab tab) =
      PendingTabDestination;

  /// The profile of the user [userId].
  const factory PendingDestination.profile(String userId) =
      PendingProfileDestination;

  /// The request [requestId] of the user (BRQ-02 S8, A18).
  const factory PendingDestination.request(String requestId) =
      PendingRequestDestination;
}

class PendingTabDestination extends PendingDestination {
  const PendingTabDestination(this.tab);

  final ClientMainTab tab;

  @override
  List<Object?> get props => [tab];
}

class PendingProfileDestination extends PendingDestination {
  const PendingProfileDestination(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

class PendingRequestDestination extends PendingDestination {
  const PendingRequestDestination(this.requestId);

  final String requestId;

  @override
  List<Object?> get props => [requestId];
}

/// An operation the guest started (join an event, create an event, ...).
/// It is only offered behind a confirmation prompt, never run silently
/// (BRQ-01 S2, AC4).
///
/// [type] is a string key each epic owns (`join_event`, `create_event`,
/// ...); the handler registered for it (`PendingActionRegistry`) runs it.
class PendingAction extends PendingIntent {
  const PendingAction({required this.type, this.eventId, this.token});

  /// The ⊕ action of the main navigation.
  static const createEventType = 'create_event';

  /// Join the event [eventId] (Story 104.2).
  static const joinEventType = 'join';

  /// Join the Private Event behind the private link [token] (Story 106.3).
  /// The token is kept on the device only (BRQ-07 R7).
  static const joinPrivateLinkType = 'join_private_link';

  /// Save the event [eventId] (Story 104.8).
  static const saveEventType = 'save';

  /// Open the chat of the event [eventId] (Story 109.1, BRQ-09 AC3).
  static const openChatType = 'open_chat';

  final String type;
  final String? eventId;

  /// The token of a private link, for [joinPrivateLinkType].
  final String? token;

  @override
  List<Object?> get props => [type, eventId, token];
}
