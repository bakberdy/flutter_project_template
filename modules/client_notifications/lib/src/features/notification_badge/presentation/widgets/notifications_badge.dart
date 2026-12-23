import 'package:client_notifications/src/features/notification_badge/presentation/blocs/notification_badge/notification_badge_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Builds [builder] with the unread items of the notification center for a
/// signed-in user, null for a guest. It rebuilds on every change of the count.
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
  Widget build(BuildContext context) =>
      BlocBuilder<NotificationBadgeBloc, NotificationBadgeState>(
        builder: (context, state) =>
            builder(context, signedIn ? state.unread : null),
      );
}
