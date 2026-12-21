// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'shared_localizations_en.dart';
import 'shared_localizations_kk.dart';
import 'shared_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of SharedLocalizations
/// returned by `SharedLocalizations.of(context)`.
///
/// Applications need to include `SharedLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/shared_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: SharedLocalizations.localizationsDelegates,
///   supportedLocales: SharedLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the SharedLocalizations.supportedLocales
/// property.
abstract class SharedLocalizations {
  SharedLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static SharedLocalizations of(BuildContext context) {
    return Localizations.of<SharedLocalizations>(context, SharedLocalizations)!;
  }

  static const LocalizationsDelegate<SharedLocalizations> delegate =
      _SharedLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get commonDismiss;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNoConnection;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server did not respond. Try again.'**
  String get errorTimeout;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again later.'**
  String get errorServiceUnavailable;

  /// No description provided for @errorSecureConnection.
  ///
  /// In en, this message translates to:
  /// **'A connection to the server could not be established.'**
  String get errorSecureConnection;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server response could not be processed.'**
  String get errorInvalidResponse;

  /// No description provided for @errorRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'The request could not be completed. Try again.'**
  String get errorRequestFailed;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorGetAppInfo.
  ///
  /// In en, this message translates to:
  /// **'App information could not be loaded.'**
  String get errorGetAppInfo;

  /// No description provided for @errorGetDeviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Device information could not be loaded.'**
  String get errorGetDeviceInfo;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// Title of the failure alert and the full-screen failure page; the failure message is shown under it.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get failureTitle;

  /// Accessible name of the main navigation.
  ///
  /// In en, this message translates to:
  /// **'Main navigation'**
  String get shellMainNavigation;

  /// Accessible name of the Settings icon button on the cover of the own profile.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// Announced on a notification while it is unread, so unread is not shown by colour alone.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationUnread;

  /// Label of the debug-only button that opens the Talker log viewer.
  ///
  /// In en, this message translates to:
  /// **'Open Talker'**
  String get debugTalkerOpen;

  /// Primary button of the guest wall: opens registration.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registrationWallRegister;

  /// Text button of the guest wall: opens sign-in for an existing account.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get registrationWallSignIn;

  /// Link of the guest wall that opens the legal documents without sign-in.
  ///
  /// In en, this message translates to:
  /// **'Documents and rules'**
  String get registrationWallDocuments;

  /// Title of the prompt that offers the action a signed-out person started before signing in; the action is a bare noun phrase from the action handler.
  ///
  /// In en, this message translates to:
  /// **'Continue with {action}?'**
  String pendingActionTitle(String action);

  /// Button that runs the offered action after sign-in.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pendingActionConfirm;

  /// Button that drops the offered action after sign-in.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pendingActionCancel;

  /// Snackbar shown when the confirmed action failed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Try again.'**
  String get pendingActionFailed;
}

class _SharedLocalizationsDelegate
    extends LocalizationsDelegate<SharedLocalizations> {
  const _SharedLocalizationsDelegate();

  @override
  Future<SharedLocalizations> load(Locale locale) {
    return SynchronousFuture<SharedLocalizations>(
      lookupSharedLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_SharedLocalizationsDelegate old) => false;
}

SharedLocalizations lookupSharedLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SharedLocalizationsEn();
    case 'kk':
      return SharedLocalizationsKk();
    case 'ru':
      return SharedLocalizationsRu();
  }

  throw FlutterError(
    'SharedLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
