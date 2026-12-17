import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the profile module that other modules open.
abstract final class ClientProfilePaths {
  static const String dataExport = '/data-export';
  static const String deleteAccount = '/delete-account';

  /// A root path opened from Settings: where the user is signed in.
  static const String devices = '/devices';

  /// A root path: the notice of a pending deletion, for a guest only. It opens
  /// above whatever the guest sees; "Back to the app" closes it.
  static const String deletionNotice = '/deletion-notice';

  /// [dueOn] is an ISO 8601 date.
  static String deletionNoticeDue({String? dueOn}) =>
      buildClientPath(deletionNotice, query: {'dueOn': dueOn});

  /// [reason] is the `name` of `DeleteAccountReason`.
  static String deleteAccountFor({String? reason}) =>
      buildClientPath(deleteAccount, query: {'reason': reason});
}
