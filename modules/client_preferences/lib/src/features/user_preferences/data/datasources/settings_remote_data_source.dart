import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:injectable/injectable.dart';

/// The settings and consents operations of the generated `/v1` client.
abstract interface class SettingsRemoteDataSource {
  Future<UserSettingsResponse> getSettings();

  Future<UserSettingsResponse> updateSettings(
    UserSettingsUpdateRequest request,
  );

  Future<UserConsentsResponse> getConsents();

  Future<UserConsentsResponse> recordConsent(UserConsentRequest request);
}

@Singleton(as: SettingsRemoteDataSource)
class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  SettingsRemoteDataSourceImpl(this._api);

  final SettingsApi _api;

  @override
  Future<UserSettingsResponse> getSettings() => _api.users.usersGetSettings();

  @override
  Future<UserSettingsResponse> updateSettings(
    UserSettingsUpdateRequest request,
  ) => _api.users.usersUpdateSettings(body: request);

  @override
  Future<UserConsentsResponse> getConsents() => _api.users.usersGetConsents();

  @override
  Future<UserConsentsResponse> recordConsent(UserConsentRequest request) =>
      _api.users.usersRecordConsent(body: request);
}
