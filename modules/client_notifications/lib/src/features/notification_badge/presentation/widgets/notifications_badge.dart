import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// Builds [builder] with the unread items of the notification center: the
/// count of the [NotificationUnreadRepository] for a signed-in user, null for
/// a guest or without the repository in the container (a test shell). It
/// rebuilds on every change of the count.
class NotificationsBadge extends StatelessWidget {
  const NotificationsBadge({
    required this.signedIn,
    required this.builder,
    super.key,
  });

  /// Whether a user is signed in; a guest has no badge.
  final bool signedIn;

  /// Builds the child with the badge count, null for no badge.
  final Widget Function(BuildContext context, int? badge) builder;

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<NotificationUnreadRepository>()) {
      return builder(context, null);
    }
    final unread = sl<NotificationUnreadRepository>();
    return StreamBuilder<int>(
      stream: unread.changes,
      initialData: unread.count,
      builder: (context, _) => builder(context, signedIn ? unread.count : null),
    );
  }
}
