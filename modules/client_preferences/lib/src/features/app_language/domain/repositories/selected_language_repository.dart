import 'package:shared/shared.dart';

/// Keeps the interface language the user chose in memory, so that every
/// screen sees the same choice. The use cases that read or save the language
/// update it. Never written to storage.
abstract interface class SelectedLanguageRepository {
  /// The held language, then every later change; null is "system default".
  /// Nothing is emitted before the language is first read or saved.
  Stream<UserLanguage?> watch();

  /// Replaces the held language with [language].
  void hold(UserLanguage? language);
}
