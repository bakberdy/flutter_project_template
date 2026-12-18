import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:equatable/equatable.dart';

/// One kind of notification and its switch: a kind that can be disabled may be
/// turned off, the others are always on.
class NotificationSetting extends Equatable {
  const NotificationSetting({
    required this.kind,
    required this.enabled,
    required this.canDisable,
  });

  final NotificationKind kind;
  final bool enabled;
  final bool canDisable;

  @override
  List<Object?> get props => [kind, enabled, canDisable];
}
