import 'package:flutter/widgets.dart';

abstract final class ClientPreferencesConstants {
  static const Locale english = Locale('en');
  static const Locale russian = Locale('ru');
  static const Locale kazakh = Locale('kk');

  /// Unsupported or missing system languages fall back to Russian
  /// (BRQ-02 R11, BRQ-14 R1).
  static const Locale defaultLocale = russian;
  static const List<Locale> supportedLocales = [english, russian, kazakh];

  static const String themeModeStorageKey = 'theme_mode';
  static const String localeStorageKey = 'language_code';

  /// Set once the in-app language and the app's language in the system
  /// settings are kept the same (iOS).
  static const String systemAppLanguageLinkedStorageKey =
      'system_app_language_linked';
}
