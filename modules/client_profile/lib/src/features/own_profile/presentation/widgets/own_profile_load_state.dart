import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_skeleton.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The own profile while it loads, or after it failed with [failure] (the
/// offline state when there is no connection) with Retry. While [retrying]
/// the failure stays on screen and Retry shows its loading state.
class OwnProfileLoadState extends StatelessWidget {
  const OwnProfileLoadState({
    required this.onRetry,
    this.failure,
    this.retrying = false,
    this.loading = const OwnProfileSkeleton(),
    super.key,
  });

  final Failure? failure;
  final bool retrying;
  final VoidCallback onRetry;

  /// Stands in for the content on the first load.
  final Widget loading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return loading;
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
