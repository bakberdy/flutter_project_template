import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/profile_not_available_failure.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/user_deleted_failure.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Someone else's profile while it loads, or after it failed with [failure]:
/// "Profile not available" (the owner blocked the viewer, BRQ-02 A1, AC2) and
/// "Deleted user" (A2) with Back and no retry; the offline state and any other
/// error with Retry. While [retrying] the failure stays on screen and Retry
/// shows its loading state.
class PublicProfileLoadState extends StatelessWidget {
  const PublicProfileLoadState({
    required this.onRetry,
    required this.onBack,
    this.failure,
    this.retrying = false,
    super.key,
  });

  final Failure? failure;
  final bool retrying;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return DsAnswerPage(
        status: DsAnswerPageStatus.loading,
        title: l10n.publicProfileLoadingTitle,
        description: l10n.publicProfileLoadingDescription,
      );
    }
    if (failure is ProfileNotAvailableFailure) {
      return DsAnswerPage(
        status: DsAnswerPageStatus.empty,
        illustration: StatusIllustration.empty,
        title: l10n.publicProfileUnavailableTitle,
        description: l10n.publicProfileUnavailableDescription,
        primaryActionLabel: l10n.publicProfileBack,
        onPrimaryAction: onBack,
      );
    }
    if (failure is UserDeletedFailure) {
      return DsAnswerPage(
        status: DsAnswerPageStatus.empty,
        illustration: StatusIllustration.empty,
        title: l10n.publicProfileDeletedTitle,
        description: l10n.publicProfileDeletedDescription,
        primaryActionLabel: l10n.publicProfileBack,
        onPrimaryAction: onBack,
      );
    }
    final offline = failure is NoConnectionFailure;
    return DsAnswerPage(
      status: offline ? DsAnswerPageStatus.offline : DsAnswerPageStatus.error,
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline
          ? l10n.ownProfileOfflineTitle
          : l10n.publicProfileErrorTitle,
      description: offline
          ? l10n.ownProfileOfflineDescription
          : failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.ownProfileRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
      secondaryActionLabel: l10n.publicProfileBack,
      onSecondaryAction: onBack,
    );
  }
}
