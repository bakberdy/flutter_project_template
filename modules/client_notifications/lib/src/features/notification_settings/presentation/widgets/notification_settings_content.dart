import 'package:client_notifications/src/common/presentation/extensions/client_notifications_context_x.dart';
import 'package:client_notifications/src/common/presentation/helpers/notification_kind_label.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The kinds the user may turn off and the kinds that stay on.
class NotificationSettingsContent extends StatelessWidget {
  const NotificationSettingsContent({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NotificationSettingsBloc, NotificationSettingsState>(
        builder: (context, state) {
          final l10n = context.l10n;
          final status = state.status;
          if (!status.isSuccess) {
            return status is ErrorStateStatus
                ? DsStateView(
                    illustration: status.failure is NoConnectionFailure
                        ? StatusIllustration.offline
                        : StatusIllustration.serverError,
                    title: l10n.notificationsLoadFailedTitle,
                    description: status.failure.messageTextOrDefault(context),
                    actionLabel: l10n.notificationsRetry,
                    onAction: () =>
                        context.read<NotificationSettingsBloc>().add(
                          const NotificationSettingsRetried(),
                        ),
                    actionLoading: state.retryButton.isLoading,
                  )
                : const Center(
                    child: DsProgress(type: DsProgressType.circular),
                  );
          }
          final optional = state.settings.optional;
          final locked = state.settings.locked;
          return ListView(
            padding: const EdgeInsets.only(bottom: DsSpacing.spacing24),
            children: [
              DsListView(
                groups: [
                  if (optional.isNotEmpty)
                    DsListGroup(
                      rounded: true,
                      header: l10n.notificationSettingsOptionalHeader,
                      footer: l10n.notificationSettingsOptionalFooter,
                      children: [
                        for (final setting in optional)
                          _OptionalRow(
                            setting: setting,
                            button:
                                state.toggleButtons[setting.kind] ??
                                ButtonStatus.disabled,
                          ),
                      ],
                    ),
                  if (locked.isNotEmpty)
                    DsListGroup(
                      rounded: true,
                      header: l10n.notificationSettingsLockedHeader,
                      footer: l10n.notificationSettingsLockedFooter,
                      children: [
                        for (final setting in locked)
                          DsSettingsRow(
                            title: notificationKindLabel(l10n, setting.kind),
                            value: l10n.notificationSettingsAlwaysOn,
                            accessory: DsSettingsAccessory.none,
                          ),
                      ],
                    ),
                ],
              ),
            ],
          );
        },
      );
}

class _OptionalRow extends StatelessWidget {
  const _OptionalRow({required this.setting, required this.button});

  final NotificationSetting setting;
  final ButtonStatus button;

  @override
  Widget build(BuildContext context) => DsSettingsRow(
    title: notificationKindLabel(context.l10n, setting.kind),
    accessory: DsSettingsAccessory.toggle,
    selected: setting.enabled,
    loading: button.isLoading,
    onSwitchChanged: button.isEnabled
        ? (enabled) => context.read<NotificationSettingsBloc>().add(
            NotificationKindToggled(setting, enabled: enabled),
          )
        : null,
  );
}
