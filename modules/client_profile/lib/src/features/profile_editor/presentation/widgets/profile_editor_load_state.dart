import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The editor while it loads, or after loading failed with [failure] (the
/// offline state when there is no connection) with Retry. While [retrying]
/// the failure stays on screen and Retry shows its loading state.
class ProfileEditorLoadState extends StatelessWidget {
  const ProfileEditorLoadState({
    required this.onRetry,
    this.failure,
    this.retrying = false,
    super.key,
  });

  final Failure? failure;
  final bool retrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return DsAnswerPage(
        status: DsAnswerPageStatus.loading,
        title: l10n.ownProfileLoadingTitle,
        description: l10n.ownProfileLoadingDescription,
      );
    }
    final offline = failure is NoConnectionFailure;
    return DsAnswerPage(
      status: offline ? DsAnswerPageStatus.offline : DsAnswerPageStatus.error,
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline ? l10n.ownProfileOfflineTitle : l10n.ownProfileErrorTitle,
      description: offline
          ? l10n.ownProfileOfflineDescription
          : failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.ownProfileRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
    );
  }
}
