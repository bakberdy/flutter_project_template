import 'package:client_notifications/src/features/notification_badge/presentation/blocs/notification_badge/notification_badge_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Keeps the Notifications tab badge current: reads the unread count when a
/// user is signed in at start, each time the app returns to the foreground and
/// when the signed-in user changes, and forgets it when [userId] becomes null
/// (sign-out). Without a user ([userId] null) it sends nothing.
///
/// It draws only its [child]; the user comes from the caller, not from a
/// bloc.
class NotificationBadgeSync extends StatefulWidget {
  const NotificationBadgeSync({
    required this.userId,
    required this.child,
    super.key,
  });

  /// The id of the signed-in user, or null when nobody is signed in.
  final String? userId;
  final Widget child;

  @override
  State<NotificationBadgeSync> createState() => _NotificationBadgeSyncState();
}

class _NotificationBadgeSyncState extends State<NotificationBadgeSync>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void didUpdateWidget(NotificationBadgeSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId == widget.userId) return;
    _add(
      widget.userId == null
          ? const NotificationBadgeEvent.cleared()
          : const NotificationBadgeEvent.refreshRequested(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    if (!mounted || widget.userId == null) return;
    _add(const NotificationBadgeEvent.refreshRequested());
  }

  void _add(NotificationBadgeEvent event) =>
      context.read<NotificationBadgeBloc>().add(event);

  @override
  Widget build(BuildContext context) => widget.child;
}
