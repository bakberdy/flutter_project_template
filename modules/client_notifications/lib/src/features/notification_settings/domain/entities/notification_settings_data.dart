import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// The notification settings screen: the per-type switches and consent C5.
class NotificationSettingsData extends Equatable {
  const NotificationSettingsData({required this.settings, this.marketing});

  /// In the contract's order (N1-N15).
  final List<NotificationSetting> settings;

  /// Null when C5 could not be read: the checkbox is then not offered.
  final MarketingConsent? marketing;

  @override
  List<Object?> get props => [settings, marketing];
}
