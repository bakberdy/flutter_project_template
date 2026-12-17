import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:equatable/equatable.dart';

/// The inline actions of a push (contract `NotificationPushAction`).
enum PushAction {
  /// N6 "I'm coming": records the Attendance Confirmation (BRQ-10 AC3).
  confirmAttendance,

  /// Every marketing push: opens the C5 checkbox (BRQ-10 S2 step 3).
  turnOffMarketing,
  unknown;

  static PushAction fromKey(String? key) => switch (key) {
    'confirm_attendance' => confirmAttendance,
    'turn_off_marketing' => turnOffMarketing,
    _ => unknown,
  };
}

/// An inline action the user tapped on [message], without opening it.
class PushActionTap extends Equatable {
  const PushActionTap({required this.action, required this.message});

  final PushAction action;
  final PushMessage message;

  @override
  List<Object?> get props => [action, message];
}
