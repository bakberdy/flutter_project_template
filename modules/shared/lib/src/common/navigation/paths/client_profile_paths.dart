import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the profile module that other modules open (BRQ-02).
abstract final class ClientProfilePaths {
  /// A root path: a public profile; a guest meets the wall (Story 102.2).
  static const String publicProfile = '/user-profile/:userId';

  /// A root path: a request; a guest meets the wall (Story 102.10).
  static const String requestDetail = '/request/:requestId';
  static const String myRequests = '/my-requests';
  static const String dataExport = '/data-export';
  static const String deleteAccount = '/delete-account';

  /// Root paths opened from Settings: where the user is signed in (BRQ-01
  /// A19) and the Commercial label (BRQ-02 S7).
  static const String devices = '/devices';
  static const String commercial = '/commercial';

  /// Root paths: the registration walls a guest meets (BRQ-01 S11).
  static const String profileWall = '/profile-wall/:userId';
  static const String requestWall = '/request-wall/:requestId';

  /// A root path: the notice of a pending deletion, for a guest only. It opens
  /// above whatever the guest sees; "Back to the app" closes it.
  static const String deletionNotice = '/deletion-notice';

  static String publicProfileOf(String userId) =>
      buildClientPath(publicProfile, params: {'userId': userId});

  static String requestDetailOf(String requestId) =>
      buildClientPath(requestDetail, params: {'requestId': requestId});

  static String profileWallOf(String userId) =>
      buildClientPath(profileWall, params: {'userId': userId});

  static String requestWallOf(String requestId) =>
      buildClientPath(requestWall, params: {'requestId': requestId});

  /// [dueOn] is an ISO 8601 date.
  static String deletionNoticeDue({String? dueOn}) =>
      buildClientPath(deletionNotice, query: {'dueOn': dueOn});

  /// [reason] is the `name` of `DeleteAccountReason`.
  static String deleteAccountFor({String? reason}) =>
      buildClientPath(deleteAccount, query: {'reason': reason});
}
