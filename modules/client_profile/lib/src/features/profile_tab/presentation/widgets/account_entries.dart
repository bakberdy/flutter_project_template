import 'dart:async';

import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The entries of the account page: what a person can open or do with the
/// account. Signing out asks first and hands the sign-out to the shell
/// through the [NavigationBloc] above.
class AccountEntries extends StatelessWidget {
  const AccountEntries({
    required this.onEdit,
    required this.onEmail,
    required this.onPassword,
    required this.onDevices,
    required this.onSettings,
    required this.onExport,
    required this.onDelete,
    super.key,
  });

  final VoidCallback onEdit;
  final VoidCallback onEmail;
  final VoidCallback onPassword;
  final VoidCallback onDevices;
  final VoidCallback onSettings;
  final VoidCallback onExport;
  final VoidCallback onDelete;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final accepted = await DsAlert.show<bool>(
      context,
      title: l10n.accountSignOutDialogTitle,
      description: l10n.accountSignOutDialogMessage,
      tone: DsOverlayTone.warning,
      primaryAction: DsOverlayAction(label: l10n.accountSignOut, value: true),
      secondaryAction: DsOverlayAction(label: l10n.dismiss, value: false),
    );
    if ((accepted ?? false) && context.mounted) {
      context.read<NavigationBloc>().add(const NavigationEvent.loggedOut());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DsListView(
      groups: [
        DsListGroup(
          rounded: true,
          children: [
            DsSettingsRow(
              title: l10n.accountEditProfile,
              leadingIcon: DsIcons.pencil,
              leadingTone: DsSettingsLeadingTone.primary,
              onTap: onEdit,
            ),
            DsSettingsRow(
              title: l10n.accountChangeEmail,
              leadingIcon: DsIcons.chatsOutline,
              leadingTone: DsSettingsLeadingTone.primary,
              onTap: onEmail,
            ),
            DsSettingsRow(
              title: l10n.accountChangePassword,
              leadingIcon: DsIcons.visibilityOff,
              leadingTone: DsSettingsLeadingTone.primary,
              onTap: onPassword,
            ),
            DsSettingsRow(
              title: l10n.sessionsTitle,
              leadingIcon: DsIcons.clock,
              leadingTone: DsSettingsLeadingTone.primary,
              onTap: onDevices,
            ),
            DsSettingsRow(
              title: l10n.profileSettings,
              leadingIcon: DsIcons.settings,
              leadingTone: DsSettingsLeadingTone.primary,
              onTap: onSettings,
            ),
          ],
        ),
        DsListGroup(
          rounded: true,
          children: [
            DsSettingsRow(
              title: l10n.dataExportTitle,
              leadingIcon: DsIcons.text,
              leadingTone: DsSettingsLeadingTone.secondary,
              onTap: onExport,
            ),
          ],
        ),
        DsListGroup(
          rounded: true,
          children: [
            DsSettingsRow(
              title: l10n.accountSignOut,
              accessory: DsSettingsAccessory.none,
              onTap: () => unawaited(_confirmSignOut(context)),
            ),
            DsSettingsRow(
              title: l10n.deleteAccountTitle,
              accessory: DsSettingsAccessory.none,
              tone: DsActionTone.destructive,
              onTap: onDelete,
            ),
          ],
        ),
      ],
    );
  }
}
