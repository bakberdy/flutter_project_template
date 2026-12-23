import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/src/features/notification_badge/presentation/notification_badge_presentation.dart';
import 'package:client_notifications/src/features/notification_center/presentation/notification_center_presentation.dart';
import 'package:client_notifications/src/features/notifications_tab/presentation/navigation/notification_target_path.dart';
import 'package:client_notifications/src/features/push_permission/presentation/push_permission_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Notifications tab: a registration wall for a guest, otherwise the
/// notification center with the push explanation or denied banner.
@RoutePage()
class NotificationsTabScreen extends StatelessWidget {
  const NotificationsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.select<UserBloc, String?>(
      (bloc) => bloc.state.user?.id,
    );
    return MainTabTickerMode(
      child: userId == null
          ? const NotificationsGuestWall()
          : NotificationCenterView(
              userId: userId,
              pathForTarget: pathForNotificationTarget,
              onUnreadRead: (unread) =>
                  NotificationBadgeScope.report(context, unread),
              banner: const PushPromptBanner(),
            ),
    );
  }
}
