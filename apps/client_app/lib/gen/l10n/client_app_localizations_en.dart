// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientAppLocalizationsEn extends ClientAppLocalizations {
  ClientAppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get mainNavigationHome => 'Home';

  @override
  String get homeTitle => 'Your app starts here';

  @override
  String get homeDescription =>
      'Add your first feature with the module generator, then show it on this screen. The README explains where to begin.';

  @override
  String get mainNavigationNotifications => 'Notifications';

  @override
  String get mainNavigationProfile => 'Profile';

  @override
  String get sessionLoadFailureTitle => 'Unable to load your session';

  @override
  String get retry => 'Try again';
}
