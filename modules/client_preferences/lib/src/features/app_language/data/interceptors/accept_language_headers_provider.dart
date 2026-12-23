import 'dart:ui';

import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/data/datasources/user_preferences_local_data_source.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Adds the interface language to every request of the app's API client, for a
/// backend that writes its texts in it.
@lazySingleton
class AcceptLanguageHeadersProvider implements ApiRequestHeadersProvider {
  const AcceptLanguageHeadersProvider(this._localDataSource);

  final UserPreferencesLocalDataSource _localDataSource;

  static const _headerName = 'Accept-Language';

  @override
  Future<Map<String, dynamic>> headers() async => {
    _headerName: await _languageCode(),
  };

  Future<String> _languageCode() async {
    final stored = await _localDataSource.getUserPreference(
      key: ClientPreferencesConstants.localeStorageKey,
    );
    final normalized = stored?.trim().toLowerCase();
    if (normalized != null &&
        ClientPreferencesConstants.supportedLocales.any(
          (locale) => locale.languageCode == normalized,
        )) {
      return normalized;
    }
    // "System default": the device language when supported, else the default
    // language.
    final device = PlatformDispatcher.instance.locale.languageCode;
    return ClientPreferencesConstants.supportedLocales.any(
          (locale) => locale.languageCode == device,
        )
        ? device
        : ClientPreferencesConstants.defaultLocale.languageCode;
  }
}
