import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before signing out (an irreversible action), then hands the sign-out
/// to the shell (BRQ-01 FR-010). Needs a [CoreNavigationBloc] above it.
Future<void> confirmSignOut(BuildContext context) async {
  final l10n = context.l10n;
  final accepted = await DsAlert.show<bool>(
    context,
    title: l10n.settingsSignOutDialogTitle,
    description: l10n.settingsSignOutDialogMessage,
    tone: DsOverlayTone.warning,
    primaryAction: DsOverlayAction(label: l10n.settingsSignOut, value: true),
    secondaryAction: DsOverlayAction(label: l10n.dismiss, value: false),
  );
  if ((accepted ?? false) && context.mounted) {
    context.read<CoreNavigationBloc>().add(
      const CoreNavigationEvent.loggedOut(),
    );
  }
}
