import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/account_status/presentation/illustrations/account_status_illustration.dart';
import 'package:core/core_navigation/core_navigation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The full-screen state of an account that is pending deletion or already
/// deleted (BRQ-01 A19, FR-010, Story 101.6).
///
/// With [signedIn] the account has a session: the only action is "Sign
/// out". Without it (a sign-in refused with `ACCOUNT_DELETION_PENDING`)
/// the only action is "Back to the app", which closes this state onto the
/// guest Feed. [dueOn] is the deletion date; a deleted account has none.
@RoutePage()
class AccountDeletionScreen extends StatelessWidget {
  const AccountDeletionScreen({
    this.dueOn,
    this.isDeleted = false,
    this.signedIn = true,
    super.key,
  });

  final DateTime? dueOn;
  final bool isDeleted;
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dueOn = this.dueOn;
    return PopScope(
      canPop: !signedIn,
      child: Scaffold(
        body: DsAnswerPage(
          status: DsAnswerPageStatus.error,
          illustration: AccountStatusIllustration.deleting,
          title: isDeleted
              ? l10n.userDeletedTitle
              : l10n.userDeletionRequestedTitle,
          description: isDeleted
              ? l10n.userDeletedMessage
              : l10n.userDeletionRequestedMessage,
          details: !isDeleted && dueOn != null
              ? l10n.userDeletionRequestedDueOn(dueOn)
              : null,
          primaryActionLabel: signedIn
              ? l10n.userDeletionSignOut
              : l10n.userDeletionBackToApp,
          onPrimaryAction: signedIn
              ? () => context.read<CoreNavigationBloc>().add(
                  const CoreNavigationEvent.loggedOut(),
                )
              : () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}
