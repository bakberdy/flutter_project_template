import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/shell/notification_target_path.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Notifications tab: a registration wall for
/// a guest,
/// otherwise the notification center with the push
/// explanation or denied banner.
@RoutePage()
class NotificationsTabScreen extends StatelessWidget {
  const NotificationsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.select<CurrentUserBloc, String?>(
      (bloc) => bloc.state.user?.id,
    );
    return MainTabTickerMode(
      child: userId == null
          ? const NotificationsGuestWall()
          : NotificationCenterView(
              userId: userId,
              pathForTarget: pathForNotificationTarget,
              banner: const PushPromptBanner(),
            ),
    );
  }
}
