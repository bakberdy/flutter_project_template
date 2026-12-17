import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/account_status/presentation/illustrations/account_status_illustration.dart';
import 'package:core/core_navigation/core_navigation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The full-screen state of a suspended or banned account (BRQ-01 A19,
/// FR-010, Story 101.6): the reason, the end date of a suspension and
/// only what a restricted session may do, Appeal (when there is a
/// decision to appeal) and Sign out. No Back, no navigation.
@RoutePage()
class AccountRestrictedScreen extends StatelessWidget {
  const AccountRestrictedScreen({required this.restriction, super.key});

  final AccountRestriction restriction;

  void _signOut(BuildContext context) => context.read<CoreNavigationBloc>().add(
    const CoreNavigationEvent.loggedOut(),
  );

  /// The suspension may have ended or been lifted: ask for the status again
  /// (`users_get_current_user` is allowed in a restricted session).
  void _checkAgain(BuildContext context) =>
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.refreshUser(),
      );

  void _appeal(BuildContext context, String appealCaseId) {
    unawaited(
      context.router.pushPath(
        // The value is the moderation decision the refusal names, not a case.
        ClientSafetyPaths.appealOf(
          appealCaseId,
          subject: AppealSubject.moderationDecision.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final banned = restriction.status == UserStatus.banned;
    final blockedUntil = restriction.blockedUntil;
    final appealCaseId = restriction.appealCaseId;
    // An end date in the past says nothing: show no date and no old reason.
    final ended = blockedUntil != null && blockedUntil.isBefore(DateTime.now());
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: DsAnswerPage(
                status: DsAnswerPageStatus.error,
                illustration: AccountStatusIllustration.blocked,
                title: banned
                    ? l10n.accountRestrictedBannedTitle
                    : l10n.accountRestrictedSuspendedTitle,
                description: ended
                    ? l10n.accountRestrictedGenericReason
                    : restriction.reason ?? l10n.accountRestrictedGenericReason,
                details: !banned && blockedUntil != null && !ended
                    ? l10n.accountRestrictedUntil(blockedUntil.toLocal())
                    : null,
                primaryActionLabel: appealCaseId == null
                    ? l10n.accountRestrictedSignOut
                    : l10n.accountRestrictedAppeal,
                onPrimaryAction: appealCaseId == null
                    ? () => _signOut(context)
                    : () => _appeal(context, appealCaseId),
                secondaryActionLabel: appealCaseId == null
                    ? null
                    : l10n.accountRestrictedSignOut,
                onSecondaryAction: appealCaseId == null
                    ? null
                    : () => _signOut(context),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: DsSpacing.spacing8),
                child: DsButton(
                  label: l10n.accountRestrictedCheckAgain,
                  type: DsButtonType.text,
                  onPressed: () => _checkAgain(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
