import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:equatable/equatable.dart';

/// The switch of every kind of notification.
class NotificationSettingList extends Equatable {
  const NotificationSettingList(this.all);

  final List<NotificationSetting> all;

  /// The kinds the user may turn off.
  List<NotificationSetting> get optional =>
      all.where((setting) => setting.canDisable).toList();

  /// The kinds that stay on.
  List<NotificationSetting> get locked =>
      all.where((setting) => !setting.canDisable).toList();

  @override
  List<Object?> get props => [all];
}
