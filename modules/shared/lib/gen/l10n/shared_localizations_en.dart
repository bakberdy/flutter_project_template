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
  String get adminPageBack => 'Back';

  @override
  String get shellSidebarCollapse => 'Collapse menu';

  @override
  String get shellSidebarExpand => 'Expand menu';

  @override
  String get shellCityHint => 'Choose city';

  @override
  String get shellLanguage => 'Language';

  @override
  String get shellLanguageHint => 'Choose language';

  @override
  String attendanceMeterValue(int value, int total) {
    return '$value of $total';
  }

  @override
  String participantPosition(int position) {
    return 'Waitlist position $position';
  }

  @override
  String participantMore(String name) {
    return 'Actions for $name';
  }

  @override
  String participantAttended(String name) {
    return 'Mark attendance: $name';
  }

  @override
  String get profileRateUnavailable => '—';

  @override
  String get profileChangeAvatar => 'Change profile photo';

  @override
  String get profileBack => 'Back';

  @override
  String get profileMore => 'More actions';

  @override
  String get profileSettings => 'Settings';

  @override
  String participantApprove(String name) {
    return 'Approve request: $name';
  }

  @override
  String participantDecline(String name) {
    return 'Decline request: $name';
  }

  @override
  String reliabilityRestrictedValue(String value) {
    return '$value, restriction applies';
  }

  @override
  String get eventSave => 'Save event';

  @override
  String get qrCodeLabel => 'Event QR code for attendance check-in';

  @override
  String get qrCodeInactive => 'QR code is not active';

  @override
  String get qrCodeLoading => 'Loading QR code';

  @override
  String get locationSelected => 'Selected';

  @override
  String get eventCancelled => 'Event cancelled';

  @override
  String get mapRouteHint => 'Opens the maps app';

  @override
  String get notificationUnread => 'Unread';

  @override
  String get messageSending => 'Sending';

  @override
  String get messageSent => 'Sent';

  @override
  String get messageFailed => 'Not sent';

  @override
  String get messageSend => 'Send message';

  @override
  String get messageActions => 'Message actions';

  @override
  String get adminNotAvailableTitle => 'Not available for your role';

  @override
  String get adminNotAvailableDescription =>
      'Your role cannot open this screen or this action. Ask a super admin if you need access.';

  @override
  String get profileViewAvatar => 'View profile photo';

  @override
  String get debugTalkerOpen => 'Open Talker';

  @override
  String get registrationWallRegister => 'Register';

  @override
  String get registrationWallSignIn => 'Already have an account? Sign in';

  @override
  String get registrationWallDocuments => 'Documents and rules';
}
