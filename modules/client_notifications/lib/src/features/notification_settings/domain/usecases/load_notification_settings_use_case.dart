import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_settings_data.dart';
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the per-type switches and consent C5 together (BRQ-10 R1, S2 step
/// 1). The switches are required; C5 that cannot be read leaves the screen
/// usable without its checkbox.
@lazySingleton
class LoadNotificationSettingsUseCase
    extends UseCase<NotificationSettingsData, NoParams> {
  LoadNotificationSettingsUseCase(this._settings, this._marketing);

  final NotificationSettingsRepository _settings;
  final MarketingConsentStore _marketing;

  @override
  FutureEither<NotificationSettingsData> call(NoParams params) async {
    final (settings, marketing) = await (
      _settings.load(),
      _marketing.read(),
    ).wait;
    return settings.map(
      (items) => NotificationSettingsData(
        settings: items,
        marketing: marketing.fold((_) => null, (consent) => consent),
      ),
    );
  }
}
