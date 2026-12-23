import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The localized text of a notification action that failed.
extension NotificationFailureTextX on Failure {
  /// What the backend said or what is wrong with the connection; otherwise
  /// [action], the text that names the action that failed.
  String notificationActionMessage(
    BuildContext context, {
    required String action,
  }) => switch (this) {
    BackendFailure(:final message) when message.trim().isNotEmpty =>
      messageTextOrDefault(context),
    NoConnectionFailure() ||
    TimeoutFailure() ||
    ServiceUnavailableFailure() ||
    SecureConnectionFailure() ||
    UnauthorizedFailure() => messageTextOrDefault(context),
    _ => action,
  };
}
