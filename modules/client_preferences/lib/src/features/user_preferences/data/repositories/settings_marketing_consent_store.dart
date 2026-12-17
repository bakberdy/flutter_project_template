import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// C5 for the notification settings (Story 110.4), read and recorded through
/// the same consents as Settings (Story 102.5).
@Singleton(as: MarketingConsentStore)
class SettingsMarketingConsentStore implements MarketingConsentStore {
  SettingsMarketingConsentStore(this._settings);

  final SettingsRepository _settings;

  @override
  FutureEither<MarketingConsent> read() async =>
      (await _settings.load()).map(_consent);

  @override
  FutureEither<MarketingConsent> record({required bool granted}) async {
    final loaded = await _settings.load();
    return loaded.fold(Left.new, (data) async {
      if (data.marketing.granted == granted) return Right(_consent(data));
      final recorded = await _settings.recordConsent(
        kind: ConsentKind.marketing,
        granted: granted,
        current: data.marketing,
      );
      return recorded.map(
        (state) => MarketingConsent(
          granted: state.granted,
          maxPerWeek: data.marketingMaxPerWeek,
          resetForNewText: state.resetForNewText,
        ),
      );
    });
  }

  MarketingConsent _consent(SettingsData data) => MarketingConsent(
    granted: data.marketing.granted,
    maxPerWeek: data.marketingMaxPerWeek,
    resetForNewText: data.marketing.resetForNewText,
  );
}
