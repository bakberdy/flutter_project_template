import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/src/common/presentation/extensions/client_notifications_context_x.dart';
import 'package:client_notifications/src/common/presentation/extensions/notification_failure_text_x.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/widgets/notification_settings_content.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Notification settings, opened by path (`ClientNotificationsPaths.settings`)
/// from the Notifications tab header and from Settings.
@RoutePage()
class NotificationSettingsScreen extends StatelessWidget
    with UiFailureHandlerMixin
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
          final failure = state.failure;
          if (failure == null) return;
          unawaited(
            handleFailure(
              failure,
              context,
              message: failure.notificationActionMessage(
                context,
                action: context.l10n.notificationSettingsSaveFailed,
              ),
            ),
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
