import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the events module that other modules open (BRQ-04, BRQ-06).
abstract final class ClientEventsPaths {
  /// A root path: the event page, for guests and users alike (Story 103.2).
  static const String eventPage = '/event/:eventId';

  /// A root path: the event form; a guest is sent to sign-in first (Story
  /// 105.1). `placeId` prefills the place, `duplicateOf` copies an own event
  /// (Story 105.7).
  static const String eventEditor = '/create-event';

  /// A root path: every popular place, opened by "All" of "Popular places"
  /// (BRQ-03 S1 step 6); a guest is sent to sign-in first (BRQ-01 R1).
  static const String popularPlaces = '/places';

  /// A root path: the page of a catalog place, opened from "Popular places"
  /// (BRQ-03 A12); a guest is sent to sign-in first (BRQ-01 R1).
  static const String placePage = '/place/:placeId';

  /// A root path: the private link screen (Story 106.1).
  static const String privateLink = '/private-link/:eventId';

  /// A root path: "Invite" (Story 106.4).
  static const String inviteUsers = '/invite/:eventId';

  /// A root path: a private link page; a guest joins through sign-in (Story
  /// 106.3).
  static const String privateInvite = '/private-invite/:token';

  static String eventPageOf(String eventId) =>
      buildClientPath(eventPage, params: {'eventId': eventId});

  static String placePageOf(String placeId) =>
      buildClientPath(placePage, params: {'placeId': placeId});

  static String createEvent({String? placeId}) =>
      buildClientPath(eventEditor, query: {'placeId': placeId});

  static String duplicateEvent(String eventId) =>
      buildClientPath(eventEditor, query: {'duplicateOf': eventId});

  static String privateLinkOf(String eventId) =>
      buildClientPath(privateLink, params: {'eventId': eventId});

  static String inviteUsersOf(String eventId) =>
      buildClientPath(inviteUsers, params: {'eventId': eventId});

  static String privateInviteOf(String token) =>
      buildClientPath(privateInvite, params: {'token': token});
}
