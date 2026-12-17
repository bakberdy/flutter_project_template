import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/src/common/presentation/extensions/client_notifications_context_x.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/widgets/notification_settings_content.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Notification settings (BRQ-10 R1, S2; Story 110.4), opened by path
/// (`ClientNotificationsPaths.settings`) from the Notifications tab header,
/// Settings → Notifications and a marketing push.
@RoutePage()
class NotificationSettingsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const NotificationSettingsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<NotificationSettingsBloc>()
          ..add(const NotificationSettingsStarted()),
    child: this,
  );

  @override
  Widget build(BuildContext context) =>
      BlocListener<NotificationSettingsBloc, NotificationSettingsState>(
        listenWhen: (previous, current) =>
            current.failure != null && previous.failure != current.failure,
        listener: (context, state) {
          DsSnackbar.show(
            context,
            message: context.l10n.notificationSettingsSaveFailed,
            tone: DsSnackbarTone.error,
          );
          context.read<NotificationSettingsBloc>().add(
            const NotificationSettingsNoticeShown(),
          );
        },
        child: Scaffold(
          appBar: DsAppBar(title: context.l10n.notificationSettingsTitle),
          body: const SafeArea(child: NotificationSettingsContent()),
        ),
      );
}
