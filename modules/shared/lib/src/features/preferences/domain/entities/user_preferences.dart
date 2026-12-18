enum UserLanguage {
  en,
  ru,
  kk;

  static UserLanguage? fromLanguageCode(String? value) => switch (value) {
    'en' => UserLanguage.en,
    'ru' => UserLanguage.ru,
    'kk' => UserLanguage.kk,
    _ => null,
  };

  String get languageCode => name;
}

enum UserTheme { system, light, dark }
