import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/consents/domain/consents_domain.dart';
import 'package:client_preferences/src/features/settings/presentation/blocs/settings/settings_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The body of the Settings screen: navigation rows, then the consent
/// checkboxes of a signed-in user, with loading, offline and error states
/// with Retry.
class SettingsContent extends StatelessWidget {
  const SettingsContent({
    required this.signedIn,
    required this.languageName,
    required this.onLanguageTap,
    required this.onAppearanceTap,
    required this.onNotificationsTap,
    required this.onDocuments,
    super.key,
  });

  /// Consents and notification settings belong to a signed-in user.
  final bool signedIn;
  final String languageName;
  final VoidCallback onLanguageTap;
  final VoidCallback onAppearanceTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onDocuments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final preferences = DsListGroup(
      rounded: true,
      children: [
        if (signedIn)
          DsSettingsRow(
            title: l10n.notificationsTitle,
            leadingIcon: DsIcons.bell,
            leadingTone: DsSettingsLeadingTone.primary,
            onTap: onNotificationsTap,
          ),
        DsSettingsRow(
          title: l10n.appearanceTitle,
          leadingIcon: DsIcons.visibility,
          leadingTone: DsSettingsLeadingTone.primary,
          onTap: onAppearanceTap,
        ),
        DsSettingsRow(
          title: l10n.languageTitle,
          leadingIcon: DsIcons.text,
          leadingTone: DsSettingsLeadingTone.primary,
          value: languageName,
          onTap: onLanguageTap,
        ),
      ],
    );
    final documents = DsListGroup(
      rounded: true,
      children: [
        DsSettingsRow(title: l10n.settingsDocuments, onTap: onDocuments),
      ],
    );
    if (!signedIn) {
      return SingleChildScrollView(
        child: DsListView(groups: [preferences, documents]),
      );
    }
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final consents = state.consents;
        if (consents == null) {
          // The load state fills what is left of the screen below the rows
          // that need no data, so its Retry is in view.
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: DsListView(groups: [preferences])),
              SliverFillRemaining(
                child: _LoadState(
                  status: state.loadStatus,
                  retryButton: state.retryButton,
                  onRetry: () => context.read<SettingsBloc>().add(
                    SettingsEvent.retried(languageCode: l10n.localeName),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: DsListView(groups: [documents])),
            ],
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: DsSpacing.spacing16),
          child: DsListView(
            groups: [
              preferences,
              _ConsentsSection(
                consents: consents,
                buttons: state.consentButtons,
              ),
              documents,
            ],
          ),
        );
      },
    );
  }
}

/// The consents as checkboxes, never switches.
class _ConsentsSection extends StatelessWidget {
  const _ConsentsSection({required this.consents, required this.buttons});

  final List<Consent> consents;
  final Map<String, ButtonStatus> buttons;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SettingsBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing12,
      children: [
        Text(
          l10n.settingsConsentsTitle,
          style: context.dsText.titleMedium?.copyWith(
            color: context.dsColors.onSurface,
          ),
        ),
        for (final consent in consents)
          DsCheckbox(
            key: ValueKey(consent.code),
            selection: consent.granted
                ? DsCheckboxSelection.checked
                : DsCheckboxSelection.unchecked,
            label: consent.title,
            description: [
              consent.description,
              // The text changed: the consent was switched off and the user
              // is told why.
              if (consent.resetForNewText) l10n.settingsConsentReset,
            ].join('\n'),
            availability:
                (buttons[consent.code] ?? ButtonStatus.disabled).isEnabled
                ? DsFieldAvailability.enabled
                : DsFieldAvailability.disabled,
            onChanged: (granted) => bloc.add(
              SettingsEvent.consentChanged(
                code: consent.code,
                granted: granted,
                languageCode: l10n.localeName,
              ),
            ),
          ),
      ],
    );
  }
}

class _LoadState extends StatelessWidget {
  const _LoadState({
    required this.status,
    required this.retryButton,
    required this.onRetry,
  });

  /// The load; anything but an error shows the loading state.
  final StateStatus status;

  /// Retry; while a retry runs the failure stays on screen and Retry loads.
  final ButtonStatus retryButton;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = this.status;
    if (status is! ErrorStateStatus) {
      return DsAnswerPage(
        status: DsAnswerPageStatus.loading,
        title: l10n.settingsLoadingTitle,
        description: l10n.settingsLoadingDescription,
      );
    }
    final failure = status.failure;
    final offline = failure is NoConnectionFailure;
    return DsAnswerPage(
      status: offline ? DsAnswerPageStatus.offline : DsAnswerPageStatus.error,
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline ? l10n.settingsOfflineTitle : l10n.settingsErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.settingsRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retryButton.isLoading,
    );
  }
}
