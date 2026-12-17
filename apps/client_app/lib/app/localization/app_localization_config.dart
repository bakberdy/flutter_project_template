import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_attendance/gen/l10n/client_attendance_localizations.dart';
import 'package:client_auth/gen/l10n/client_auth_localizations.dart';
import 'package:client_chats/gen/l10n/client_chats_localizations.dart';
import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:client_plans/gen/l10n/client_plans_localizations.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_safety/gen/l10n/client_safety_localizations.dart';
import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

final class AppLocalizationConfig {
  static const defaultLocale =
      ClientPreferencesLocalizationConfig.defaultLocale;
  static const supportedLocales =
      ClientPreferencesLocalizationConfig.supportedLocales;

  static const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
      [
        ...GlobalMaterialLocalizations.delegates,
        ClientAttendanceLocalizations.delegate,
        ClientAuthLocalizations.delegate,
        ClientChatsLocalizations.delegate,
        ClientEventsLocalizations.delegate,
        ClientFeedLocalizations.delegate,
        ClientNotificationsLocalizations.delegate,
        ClientPlansLocalizations.delegate,
        ClientProfileLocalizations.delegate,
        ClientPreferencesLocalizations.delegate,
        ClientSafetyLocalizations.delegate,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
        ClientAppLocalizations.delegate,
      ];
}
