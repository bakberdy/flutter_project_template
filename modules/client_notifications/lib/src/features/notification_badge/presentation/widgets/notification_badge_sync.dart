import 'dart:async';

import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart';
import 'package:client_notifications/src/features/notification_badge/domain/usecases/refresh_notification_badge_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// Keeps the Notifications tab badge current: reads the unread count when a
/// user is signed in at start, each time the app returns to the foreground and
/// when the signed-in user changes, and forgets it when [userId] becomes null
/// (sign-out). Without a user ([userId] null) it sends nothing. Without a
/// [RefreshNotificationBadgeUseCase] in the container (a test shell) it does
/// nothing.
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
    if (widget.userId == null) {
      // After the frame: the repository also has listeners outside this subtree,
      // which must not be marked for a rebuild during this one.
      WidgetsBinding.instance.addPostFrameCallback((_) => _forget());
    } else {
      _refresh();
    }
  }

  void _forget() {
    if (mounted && widget.userId != null) return;
    if (sl.isRegistered<NotificationUnreadRepository>()) {
      sl<NotificationUnreadRepository>().clear();
    }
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
    if (!mounted || !sl.isRegistered<RefreshNotificationBadgeUseCase>()) {
      return;
    }
    if (widget.userId == null) return;
    unawaited(sl<RefreshNotificationBadgeUseCase>()(const NoParams()));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
