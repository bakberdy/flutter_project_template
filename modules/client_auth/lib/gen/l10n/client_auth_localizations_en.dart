// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientAuthLocalizationsEn extends ClientAuthLocalizations {
  ClientAuthLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authTitle => 'Sign in';

  @override
  String get appUpdateBannerTitle => 'A new version is available';

  @override
  String get appUpdateAction => 'Update';

  @override
  String get appUpdateRequiredTitle => 'Update the app';

  @override
  String get appUpdateRequiredDescription =>
      'This version of the app is no longer supported. Update the app to keep using it.';

  @override
  String get appUpdateStoreFailedDescription =>
      'We couldn\'t open the store. Try again, or find the app in your app store.';

  @override
  String maintenanceBannerTitle(String date, String start, String end) {
    return 'Planned maintenance $date $start–$end';
  }

  @override
  String maintenanceBannerTitleMultiDay(String start, String end) {
    return 'Planned maintenance $start – $end';
  }

  @override
  String maintenanceBlockingTitle(String end) {
    return 'The app is under maintenance until $end';
  }

  @override
  String get maintenanceBlockingDescription =>
      'Your unsaved changes are kept. Try again in a moment.';

  @override
  String get updateAndMaintenanceRetry => 'Try again';

  @override
  String get authDocuments => 'Legal documents';

  @override
  String get authBrowserHeadline => 'Sign in or create an account';

  @override
  String get authBrowserDescription =>
      'The sign-in page opens in your browser. You come back to the app when you are done.';

  @override
  String get authBrowserSignIn => 'Sign in';

  @override
  String get authBrowserRegister => 'Create account';

  @override
  String get authBrowserNoBrowser =>
      'This device has no browser. Install or turn on a browser and try again.';

  @override
  String get authBrowserRefused =>
      'The sign-in service did not let you in. Try again.';
}
