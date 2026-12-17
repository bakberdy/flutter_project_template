import 'package:client_notifications/src/common/presentation/extensions/client_notifications_context_x.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/helpers/notification_type_label.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The types the user may turn off, the types that stay on, and consent C5
/// as an unticked-by-default checkbox (BRQ-10 R1, S2, AC1, AC6, AC8).
class NotificationSettingsContent extends StatelessWidget {
  const NotificationSettingsContent({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NotificationSettingsBloc, NotificationSettingsState>(
        builder: (context, state) {
          final l10n = context.l10n;
          final data = state.data;
          if (data == null) {
            return state.loadFailure != null
                ? DsStateView(
                    illustration: StatusIllustration.serverError,
                    title: l10n.notificationsLoadFailedTitle,
                    description: l10n.notificationsLoadFailedDescription,
                    actionLabel: l10n.notificationsRetry,
                    onAction: () =>
                        context.read<NotificationSettingsBloc>().add(
                          const NotificationSettingsStarted(),
                        ),
                    actionLoading:
                        state.status == NotificationSettingsStatus.loading,
                  )
                : const Center(
                    child: DsProgress(type: DsProgressType.circular),
                  );
          }
          final optional = data.settings.where((s) => s.canDisable).toList();
          final locked = data.settings.where((s) => !s.canDisable).toList();
          final marketing = data.marketing;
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
                            saving: state.saving.contains(setting.key),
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
                            title: notificationTypeLabel(l10n, setting.type),
                            value: l10n.notificationSettingsAlwaysOn,
                            accessory: DsSettingsAccessory.none,
                          ),
                      ],
                    ),
                ],
              ),
              if (marketing != null)
                _MarketingConsent(
                  consent: marketing,
                  saving: state.savingMarketing,
                ),
            ],
          );
        },
      );
}

class _OptionalRow extends StatelessWidget {
  const _OptionalRow({required this.setting, required this.saving});

  final NotificationSetting setting;
  final bool saving;

  @override
  Widget build(BuildContext context) => DsSettingsRow(
    title: notificationTypeLabel(context.l10n, setting.type),
    accessory: DsSettingsAccessory.toggle,
    selected: setting.enabled,
    loading: saving,
    onSwitchChanged: (enabled) => context.read<NotificationSettingsBloc>().add(
      NotificationTypeToggled(setting, enabled: enabled),
    ),
  );
}

class _MarketingConsent extends StatelessWidget {
  const _MarketingConsent({required this.consent, required this.saving});

  final MarketingConsent consent;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing12,
        children: [
          if (consent.resetForNewText && !consent.granted)
            DsBanner(
              title: l10n.notificationSettingsMarketingResetTitle,
              message: l10n.notificationSettingsMarketingResetMessage,
            ),
          DsCheckbox(
            selection: consent.granted
                ? DsCheckboxSelection.checked
                : DsCheckboxSelection.unchecked,
            label: l10n.notificationSettingsMarketingLabel,
            description: l10n.notificationSettingsMarketingDescription(
              consent.maxPerWeek,
            ),
            availability: saving
                ? DsFieldAvailability.disabled
                : DsFieldAvailability.enabled,
            onChanged: (granted) =>
                context.read<NotificationSettingsBloc>().add(
                  MarketingConsentToggled(granted: granted),
                ),
          ),
        ],
      ),
    );
  }
}
