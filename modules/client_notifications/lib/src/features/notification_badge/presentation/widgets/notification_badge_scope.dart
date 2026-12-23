import 'package:client_notifications/src/features/notification_badge/presentation/blocs/notification_badge/notification_badge_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// Creates and closes the [NotificationBadgeBloc] and provides it to [child].
class NotificationBadgeScope extends StatelessWidget {
  const NotificationBadgeScope({required this.child, super.key});

  final Widget child;

  /// Hands the badge a count that was just read.
  static void report(BuildContext context, int unread) => context
      .read<NotificationBadgeBloc>()
      .add(NotificationBadgeEvent.countRead(unread));

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => context.di<NotificationBadgeBloc>(),
    child: child,
  );
}
