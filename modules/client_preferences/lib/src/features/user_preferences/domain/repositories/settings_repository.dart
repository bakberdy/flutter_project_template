import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Reads and changes the settings and consents (`users_get_settings`,
/// `users_update_settings`, `users_get_consents`, `users_record_consent`).
abstract interface class SettingsRepository {
  FutureEither<SettingsData> load();

  /// Saves the feed mode; false is the non-personalized feed.
  FutureEither<Unit> setFeedPersonalized({required bool personalized});

  /// Records a consent change with the document versions in force and
  /// returns the consent as the server stored it.
  FutureEither<ConsentState> recordConsent({
    required ConsentKind kind,
    required bool granted,
    required ConsentState current,
  });
}
