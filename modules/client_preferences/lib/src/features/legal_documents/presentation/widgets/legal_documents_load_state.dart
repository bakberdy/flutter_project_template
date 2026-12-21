import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// Nothing to show yet: loading, or the failed load with Retry. Offline it
/// means that nothing was downloaded before.
class LegalDocumentsLoadState extends StatelessWidget {
  const LegalDocumentsLoadState({
    required this.status,
    required this.retryButton,
    required this.onRetry,
    super.key,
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
        title: l10n.legalLoadingTitle,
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
      title: offline ? l10n.settingsOfflineTitle : l10n.legalErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.settingsRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retryButton.isLoading,
    );
  }
}
