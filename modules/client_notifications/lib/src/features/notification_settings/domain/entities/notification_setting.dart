import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:equatable/equatable.dart';

/// One service notification type and its switch (contract
/// `NotificationSetting`, BRQ-10 R1): optional types can be turned off,
/// the others are always on.
class NotificationSetting extends Equatable {
  const NotificationSetting({
    required this.key,
    required this.enabled,
    required this.canDisable,
  });

  /// The contract's `NotificationServiceType`.
  final String key;
  final bool enabled;
  final bool canDisable;

  NotificationKind get type => NotificationKind.fromKey(key);

  NotificationSetting withEnabled({required bool enabled}) =>
      NotificationSetting(key: key, enabled: enabled, canDisable: canDisable);

  @override
  List<Object?> get props => [key, enabled, canDisable];
}
