import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/config/router/client_preferences_router.dart';
import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/locale/locale_bloc.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/helpers/confirm_sign_out.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/widgets/settings_content.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Settings (BRQ-02 S4 steps 1–2, R6, R11): the interface language and
/// appearance, the non-personalized feed, the notification settings, the
/// consents (precise location C2, marketing C5) as checkboxes and the account
/// rows (commercial activity, devices, data, log out). No analytics consent
/// exists.
@RoutePage()
class SettingsScreen extends StatelessWidget implements AutoRouteWrapper {
  const SettingsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) {
      final bloc = context.di<SettingsBloc>();
      // A guest has no settings: nothing is requested for them (BRQ-14).
      if (_isSignedIn(context)) bloc.add(const SettingsEvent.started());
      return bloc;
    },
    child: this,
  );

  static bool _isSignedIn(BuildContext context) =>
      context.read<CurrentUserReader>().userId != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_isSignedIn(context)) {
      return Scaffold(
        appBar: DsAppBar(title: l10n.settingsTitle),
        body: SafeArea(
          child: DsAnswerPage(
            status: DsAnswerPageStatus.empty,
            illustration: StatusIllustration.empty,
            title: l10n.settingsGuestTitle,
            description: l10n.settingsGuestDescription,
            primaryActionLabel: l10n.settingsGuestAction,
            onPrimaryAction: () => unawaited(context.startSignIn()),
          ),
        ),
      );
    }
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          previous.failureSerial != current.failureSerial,
      listener: (context, state) {
        final failure = state.saveFailure;
        if (failure == null) return;
        DsSnackbar.show(
          context,
          message: failure.messageTextOrDefault(context),
          tone: DsSnackbarTone.error,
        );
      },
      child: Scaffold(
        appBar: DsAppBar(title: l10n.settingsTitle),
        body: SafeArea(
          child: SettingsContent(
            languageName: _languageName(
              context,
              context.select<LocaleBloc, String?>(
                (bloc) => bloc.state.languageCode,
              ),
            ),
            onLanguageTap: () => unawaited(
              context.router.push(const UserPreferencesLocaleRoute()),
            ),
            onAppearanceTap: () => unawaited(
              context.router.push(const UserPreferencesAppearanceRoute()),
            ),
            // The notification settings of Story 110.4.
            onNotificationsTap: () => unawaited(
              context.router.pushPath(ClientNotificationsPaths.settings),
            ),
            onCommercial: () => unawaited(
              context.router.pushPath(ClientProfilePaths.commercial),
            ),
            onDevices: () => unawaited(
              context.router.pushPath(ClientProfilePaths.devices),
            ),
            onDocuments: () => unawaited(
              context.router.pushPath(ClientPreferencesPaths.legalDocuments),
            ),
            onSignOut: () => unawaited(confirmSignOut(context)),
            onDownloadData: () => unawaited(
              context.router.pushPath(ClientProfilePaths.dataExport),
            ),
            onDeleteAccount: () => unawaited(
              context.router.pushPath(ClientProfilePaths.deleteAccountFor()),
            ),
            onWithdrawPersonalData: () =>
                unawaited(_confirmWithdrawal(context)),
            onBlockedUsers: () => unawaited(
              context.router.pushPath(ClientSafetyPaths.blockedUsers),
            ),
            onReportProblem: () => unawaited(
              context.router.pushPath(
                ClientSafetyPaths.reportOf(
                  kind: ReportTargetKind.platform.name,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Withdrawing C1 is treated as deleting the account after a confirmation
  /// (BRQ-02 A7, BRQ-01 R9): on "Continue" the deletion flow opens with the
  /// consent-withdrawn reason, and the user still confirms there.
  static Future<void> _confirmWithdrawal(BuildContext context) async {
    final l10n = context.l10n;
    final proceed = await DsAlert.show<bool>(
      context,
      title: l10n.settingsWithdrawTitle,
      description: l10n.settingsWithdrawMessage,
      tone: DsOverlayTone.error,
      primaryAction: DsOverlayAction(
        label: l10n.settingsWithdrawContinue,
        value: true,
        destructive: true,
      ),
      secondaryAction: DsOverlayAction(label: l10n.dismiss, value: false),
    );
    if ((proceed ?? false) && context.mounted) {
      unawaited(
        context.router.pushPath(
          ClientProfilePaths.deleteAccountFor(
            reason: DeleteAccountReason.consentWithdrawn.name,
          ),
        ),
      );
    }
  }

  static String _languageName(BuildContext context, String? code) {
    final l10n = context.l10n;
    if (code == ClientPreferencesConstants.kazakh.languageCode) {
      return l10n.languageKazakhNative;
    }
    if (code == ClientPreferencesConstants.russian.languageCode) {
      return l10n.languageRussianNative;
    }
    if (code == ClientPreferencesConstants.english.languageCode) {
      return l10n.languageEnglishNative;
    }
    return l10n.languageSystemDefault;
  }
}
