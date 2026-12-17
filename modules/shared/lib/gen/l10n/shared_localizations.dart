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

  /// Accessible name of the main navigation (Product/Mobile/BottomNavigation).
  ///
  /// In en, this message translates to:
  /// **'Main navigation'**
  String get shellMainNavigation;

  /// Product/Desktop/AdminPageHeader: the back action above the title of a Web Admin page opened from another page.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get adminPageBack;

  /// Product/Desktop/Sidebar icon button (Arrow Back) that switches to the compact layout.
  ///
  /// In en, this message translates to:
  /// **'Collapse menu'**
  String get shellSidebarCollapse;

  /// Product/Desktop/Sidebar icon button (Arrow Forward) that switches to the expanded layout.
  ///
  /// In en, this message translates to:
  /// **'Expand menu'**
  String get shellSidebarExpand;

  /// Accessibility hint of the tappable city in Product/Mobile/Header: what activating it does.
  ///
  /// In en, this message translates to:
  /// **'Choose city'**
  String get shellCityHint;

  /// Accessibility hint of the language button of Product/Desktop/Header (its label is the current language, e.g. RU) and title of the language menu it opens.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get shellLanguage;

  /// Accessibility hint of the language button of Product/Desktop/Header: what activating it does.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get shellLanguageHint;

  /// Accessible value of the attendance meter (ReliabilityCard, ProfileStats): filled segments of all segments.
  ///
  /// In en, this message translates to:
  /// **'{value} of {total}'**
  String attendanceMeterValue(int value, int total);

  /// Accessible name of the waitlist position number at the start of Product/Shared/ParticipantRow.
  ///
  /// In en, this message translates to:
  /// **'Waitlist position {position}'**
  String participantPosition(int position);

  /// Accessible name of the More (⋮) button of Product/Shared/ParticipantRow; name is the participant's display name.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String participantMore(String name);

  /// Accessible name of the attendance checkbox of Product/Shared/ParticipantRow (Role=Attendance); gender-neutral; name is the participant's display name.
  ///
  /// In en, this message translates to:
  /// **'Mark attendance: {name}'**
  String participantAttended(String name);

  /// Value of the attendance rate in Product/Shared/ProfileStats before 3 recorded events (BRQ-02 R3): a dash, the same in every language.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get profileRateUnavailable;

  /// Accessibility hint of the avatar in the own Product/Shared/ProfileHeader: it opens the photo actions.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get profileChangeAvatar;

  /// Accessible name of the Back icon button on the cover of another person's Product/Shared/ProfileHeader.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get profileBack;

  /// Accessible name of the More icon button on the cover of another person's Product/Shared/ProfileHeader.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get profileMore;

  /// Accessible name of the Settings icon button on the cover of the own Product/Shared/ProfileHeader.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// Accessible name of the Approve button of Product/Shared/ParticipantRow (Role=Request); name is the requester's display name.
  ///
  /// In en, this message translates to:
  /// **'Approve request: {name}'**
  String participantApprove(String name);

  /// Accessible name of the Decline button of Product/Shared/ParticipantRow (Role=Request); name is the requester's display name.
  ///
  /// In en, this message translates to:
  /// **'Decline request: {name}'**
  String participantDecline(String name);

  /// Accessible text of the value of Product/Shared/ReliabilityCard in State=Restricted (shown in Error colour): the value and that the reliability restriction applies (BRQ-02 R4).
  ///
  /// In en, this message translates to:
  /// **'{value}, restriction applies'**
  String reliabilityRestrictedValue(String value);

  /// Accessible name of the Save toggle (bookmark) of Product/Shared/EventCard; the toggled state is announced separately.
  ///
  /// In en, this message translates to:
  /// **'Save event'**
  String get eventSave;

  /// Accessible name of Product/Shared/QRCode in State=Active (BRQ-06 S1).
  ///
  /// In en, this message translates to:
  /// **'Event QR code for attendance check-in'**
  String get qrCodeLabel;

  /// Accessible name of Product/Shared/QRCode in State=Inactive (not yet valid or expired).
  ///
  /// In en, this message translates to:
  /// **'QR code is not active'**
  String get qrCodeInactive;

  /// Accessible name of Product/Shared/QRCode in State=Loading.
  ///
  /// In en, this message translates to:
  /// **'Loading QR code'**
  String get qrCodeLoading;

  /// Mark of Product/Shared/LocationCard in Selection=Selected: the place chosen while creating an event (BRQ-04 S7).
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get locationSelected;

  /// Announced first by Product/Shared/EventCard in Status=Cancelled; the caller's status text may say more.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get eventCancelled;

  /// Accessible hint of the Route button of Product/Shared/PlaceRoute: it opens 2GIS or the device's map app (BRQ-14 S3.2).
  ///
  /// In en, this message translates to:
  /// **'Opens the maps app'**
  String get mapRouteHint;

  /// Announced by Product/Shared/NotificationItem while unread, so unread is not shown by colour alone (BRQ-10 S3).
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationUnread;

  /// Delivery state of an outgoing Product/Shared/MessageBubble (BRQ-09 S1).
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get messageSending;

  /// Delivery state of an outgoing Product/Shared/MessageBubble (BRQ-09 S1 step 2).
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get messageSent;

  /// Delivery state of an outgoing Product/Shared/MessageBubble that failed (BRQ-09 A4).
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get messageFailed;

  /// Accessible name of the send button of Product/Shared/MessageComposer.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get messageSend;

  /// Accessible long-press action of Product/Shared/MessageBubble: opens report and block (BRQ-09 S2, S3).
  ///
  /// In en, this message translates to:
  /// **'Message actions'**
  String get messageActions;

  /// Title of the state a Web Admin screen shows when the staff role cannot open it or the server answers 403 (BRQ-13 R11).
  ///
  /// In en, this message translates to:
  /// **'Not available for your role'**
  String get adminNotAvailableTitle;

  /// Description under the not-available title of the Web Admin.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot open this screen or this action. Ask a super admin if you need access.'**
  String get adminNotAvailableDescription;

  /// Accessibility hint of the avatar in the other-view Product/Shared/ProfileHeader: it opens the photo full screen.
  ///
  /// In en, this message translates to:
  /// **'View profile photo'**
  String get profileViewAvatar;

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

  /// Link of the guest wall that opens the legal documents without sign-in (BRQ-14 S2.4, AC5).
  ///
  /// In en, this message translates to:
  /// **'Documents and rules'**
  String get registrationWallDocuments;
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
