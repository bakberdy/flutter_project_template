// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'shared_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SharedLocalizationsEn extends SharedLocalizations {
  SharedLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonOk => 'OK';

  @override
  String get commonDismiss => 'Dismiss';

  @override
  String get errorNoConnection => 'No internet connection';

  @override
  String get errorTimeout => 'The server did not respond. Try again.';

  @override
  String get errorServiceUnavailable =>
      'The service is temporarily unavailable. Try again later.';

  @override
  String get errorSecureConnection =>
      'A connection to the server could not be established.';

  @override
  String get errorInvalidResponse =>
      'The server response could not be processed.';

  @override
  String get errorRequestFailed =>
      'The request could not be completed. Try again.';

  @override
  String get errorUnauthorized => 'Your session has expired. Sign in again.';

  @override
  String get errorGetAppInfo => 'App information could not be loaded.';

  @override
  String get errorGetDeviceInfo => 'Device information could not be loaded.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String get failureTitle => 'Something went wrong';

  @override
  String get shellMainNavigation => 'Main navigation';

  @override
  String get profileSettings => 'Settings';

  @override
  String get notificationUnread => 'Unread';

  @override
  String get debugTalkerOpen => 'Open Talker';

  @override
  String get registrationWallRegister => 'Register';

  @override
  String get registrationWallSignIn => 'Already have an account? Sign in';

  @override
  String get registrationWallDocuments => 'Documents and rules';

  @override
  String pendingActionTitle(String action) {
    return 'Continue with $action?';
  }

  @override
  String get pendingActionConfirm => 'Continue';

  @override
  String get pendingActionCancel => 'Cancel';

  @override
  String get pendingActionFailed => 'Could not complete the action. Try again.';
}
