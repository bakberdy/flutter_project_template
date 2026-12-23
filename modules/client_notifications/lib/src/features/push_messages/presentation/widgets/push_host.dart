import 'dart:async';

import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/push_messages/domain/usecases/watch_foreground_push_use_case.dart';
import 'package:client_notifications/src/features/push_messages/domain/usecases/watch_push_opens_use_case.dart';
import 'package:client_notifications/src/features/push_token/domain/push_token_domain.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/widgets.dart';

/// Push for the whole app, placed above the navigator by the client app:
/// - registers this device's token at launch and at each sign-in, and again
///   when the provider rotates it;
/// - hands the unread count to [onUnreadRead] for each push received while
///   the app is open and for each tapped one;
/// - hands the screen of a tapped push to [onOpen] (through [pathForTarget]),
///   which opens it (sign-in first when the session expired).
///
/// Without the use cases in the container (a test shell) it does nothing.
class PushHost extends StatefulWidget {
  const PushHost({
    required this.signedIn,
    required this.pathForTarget,
    required this.onOpen,
    required this.onUnreadRead,
    required this.child,
    super.key,
  });

  final bool signedIn;

  /// The path of the screen a tapped push opens; null when its target leads
  /// nowhere. The app knows its screens, the module does not.
  final String? Function(NotificationTarget target) pathForTarget;
  final void Function(String path) onOpen;
  final void Function(int unread) onUnreadRead;
  final Widget child;

  @override
  State<PushHost> createState() => _PushHostState();
}

class _PushHostState extends State<PushHost> {
  final List<StreamSubscription<Object?>> _subscriptions = [];
  final List<ObservableUseCase<Object?, Object?>> _watchers = [];

  @override
  void initState() {
    super.initState();
    if (!sl.isRegistered<WatchPushOpensUseCase>()) return;
    final params = PushWatchParams(
      signedIn: () => mounted && widget.signedIn,
    );
    final opens = sl<WatchPushOpensUseCase>();
    final foreground = sl<WatchForegroundPushUseCase>();
    final rotation = sl<WatchPushTokenRotationUseCase>();
    _watchers.addAll([opens, foreground, rotation]);
    _subscriptions
      ..add(opens.connect(params).listen(_open))
      ..add(foreground.connect(const NoParams()).listen(_readUnread))
      ..add(rotation.connect(params).listen(null));
    if (widget.signedIn) _sync();
  }

  @override
  void didUpdateWidget(PushHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.signedIn && !oldWidget.signedIn) _sync();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    for (final watcher in _watchers) {
      unawaited(watcher.disconnect());
    }
    super.dispose();
  }

  void _sync() {
    if (!sl.isRegistered<SyncPushTokenUseCase>()) return;
    unawaited(sl<SyncPushTokenUseCase>()(const SyncPushTokenParams()));
  }

  /// A push that cannot be read opens nothing.
  void _open(Either<Failure, OpenedPush> push) => push.fold((_) {}, (push) {
    final (:target, :unread) = push;
    if (unread != null) widget.onUnreadRead(unread);
    if (target == null) return;
    final path = widget.pathForTarget(target);
    if (path != null) widget.onOpen(path);
  });

  void _readUnread(Either<Failure, int> unread) =>
      unread.fold((_) {}, widget.onUnreadRead);

  @override
  Widget build(BuildContext context) => widget.child;
}
