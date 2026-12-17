import 'dart:ui';

import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AcceptLanguageHeadersProvider implements ApiRequestHeadersProvider {
  AcceptLanguageHeadersProvider(this._localStorage);

  final LocalStorage _localStorage;

  static const _headerName = 'Accept-Language';

  @override
  Future<Map<String, dynamic>> headers() async => {
    _headerName: await _languageCode(),
  };

  Future<String> _languageCode() async {
    final stored = await _localStorage.read(
      key: ClientPreferencesConstants.localeStorageKey,
    );
    final normalized = stored?.trim().toLowerCase();
    if (normalized != null &&
        ClientPreferencesConstants.supportedLocales.any(
          (locale) => locale.languageCode == normalized,
        )) {
      return normalized;
    }
    // "System default": the device language when supported, else Russian
    // (BRQ-02 R11, BRQ-14 R1).
    final device = PlatformDispatcher.instance.locale.languageCode;
    return ClientPreferencesConstants.supportedLocales.any(
          (locale) => locale.languageCode == device,
        )
        ? device
        : ClientPreferencesConstants.defaultLocale.languageCode;
  }
}
