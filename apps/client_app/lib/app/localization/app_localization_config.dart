import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_auth/gen/l10n/client_auth_localizations.dart';
import 'package:client_home/gen/l10n/client_home_localizations.dart';
import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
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
        ClientAuthLocalizations.delegate,
        ClientHomeLocalizations.delegate,
        ClientNotificationsLocalizations.delegate,
        ClientProfileLocalizations.delegate,
        ClientPreferencesLocalizations.delegate,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
        ClientAppLocalizations.delegate,
      ];
}
