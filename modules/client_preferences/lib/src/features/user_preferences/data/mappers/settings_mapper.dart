import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_document.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';

extension SettingsMapper on UserSettingsResponse {
  bool get personalized => feedMode == UserFeedMode.personalized;
}

extension ConsentStateMapper on UserConsentState {
  ConsentState toEntity() => ConsentState(
    granted: granted,
    documents: [
      for (final document in documents)
        ConsentDocument(
          type: document.documentType.toJson(),
          version: document.version,
        ),
    ],
    changedAt: changedAt,
    resetForNewText: resetDueToTextChange,
  );
}

extension SettingsDataMapper on (UserSettingsResponse, UserConsentsResponse) {
  SettingsData toEntity() => SettingsData(
    feedPersonalized: $1.personalized,
    personalData: $2.c1.toEntity(),
    location: $2.c2.toEntity(),
    marketing: $2.c5.toEntity(),
    marketingMaxPerWeek: $2.marketingMaxSendsPer7Days.value,
  );
}
