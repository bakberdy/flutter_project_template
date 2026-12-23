import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/extensions/failure_ui_x.dart';
import 'package:shared/src/common/presentation/illustrations/status_illustration.dart';

/// Shows a failure the way its [FailureType] asks for.
mixin UiFailureHandlerMixin {
  /// Shows [failure] with [message], or with its general text when a feature
  /// has no words of its own for it. A silent failure shows nothing.
  ///
  /// A failure the screen already shows next to its content (a field error)
  /// is not passed here, so an inline one without such a place is a snackbar.
  Future<void> handleFailure(
    Failure failure,
    BuildContext context, {
    String? message,
  }) async {
    final text = message ?? failure.messageTextOrDefault(context);

    switch (failure.details?.type) {
      case FailureType.alert:
        await _showAlert(context, text);
      case FailureType.snackbar || FailureType.inline || null:
        DsSnackbar.show(
          context,
          message: text,
          tone: DsSnackbarTone.error,
        );
      case FailureType.banner:
        await _showBanner(context, text);
      case FailureType.fullScreen:
        await _showFullscreen(context, text);
      case FailureType.silent:
        break;
    }
  }

  Future<void> _showAlert(BuildContext context, String message) {
    final l10n = context.l10n;
    return DsAlert.show<void>(
      context,
      title: l10n.failureTitle,
      description: message,
      tone: DsOverlayTone.error,
      primaryAction: DsOverlayAction(label: l10n.commonOk),
    );
  }

  Future<void> _showBanner(BuildContext context, String message) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    assert(
      messenger != null,
      'A banner failure needs a ScaffoldMessenger above the context',
    );
    // Never drop a failure: without a messenger it becomes an alert.
    if (messenger == null) return _showAlert(context, message);
    messenger
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          // The design-system banner draws the surface, icon, text and close.
          padding: EdgeInsets.zero,
          leadingPadding: EdgeInsets.zero,
          backgroundColor: context.dsColors.surface,
          dividerColor: context.dsColors.surface,
          elevation: 0,
          content: DsBanner(
            title: message,
            tone: DsBannerTone.error,
            layout: DsBannerLayout.fullWidth,
            onClose: messenger.hideCurrentMaterialBanner,
          ),
          // MaterialBanner asserts at least one action; the banner's own
          // close is the action, so the slot holds an empty box.
          actions: const [SizedBox.shrink()],
        ),
      );
  }

  /// A full-screen dialog over the whole app, not a page: like the alert, it
  /// opens over the current page and closes back to it.
  Future<void> _showFullscreen(BuildContext context, String message) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog.fullscreen(
        child: PopScope(
          canPop: false,
          child: Scaffold(
            body: SafeArea(
              child: DsAnswerPage(
                status: DsAnswerPageStatus.error,
                illustration: StatusIllustration.error,
                title: l10n.failureTitle,
                description: message,
                primaryActionLabel: l10n.commonDismiss,
                onPrimaryAction: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
