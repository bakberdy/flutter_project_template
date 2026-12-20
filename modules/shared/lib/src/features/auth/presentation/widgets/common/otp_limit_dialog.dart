import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// The limit state of sign-in by SMS code
/// (too many wrong codes or code requests; the exact retry time is shown).
///
/// The content of a `DsBottomSheet` (decision C1): the sheet gives the
/// surface and handle. Centred column gap 16: the 64 `Error` badge (12 %
/// tint) with the 28 `Error` glyph, [title] (`headline/small`, a header),
/// [message] (`body/medium`) and [timer] (`label/large`), both `On Surface
/// Variant`, wrapping, never truncated. The full-width
/// `Button/Primary` [retryLabel] renders [retryButton] (enabled is the Figma
/// `State=Ready`), and the `Button/Text` [backLabel] returns to the phone
/// number. The screen's Bloc ticks [timer] and decides [retryButton]; the
/// copy is the screen's (decision O1).
///
/// Announcements: [timer] is not a live region (it changes every second);
/// when [retryButton] turns enabled the dialog announces the new [timer]
/// text once.
/// Without a width bound it takes the Figma 392.
class OtpLimitDialog extends StatefulWidget {
  const OtpLimitDialog({
    required this.message,
    required this.timer,
    this.title,
    this.retryButton = ButtonStatus.disabled,
    this.retryLabel,
    this.onRetry,
    this.backLabel,
    this.onBack,
    super.key,
  });

  /// For example «Слишком много попыток».
  final String? title;

  /// Figma `Message`.
  final String message;

  /// Figma `Timer`, for example «Повторить через 59:12».
  final String timer;

  /// The state of Retry; enabled is the Figma `State=Ready`: the wait is
  /// over.
  final ButtonStatus retryButton;

  /// «Повторить»; hidden without [onRetry].
  final String? retryLabel;
  final VoidCallback? onRetry;

  /// «Назад к вводу номера»; hidden without [onBack].
  final String? backLabel;
  final VoidCallback? onBack;

  @override
  State<OtpLimitDialog> createState() => _OtpLimitDialogState();
}

class _OtpLimitDialogState extends State<OtpLimitDialog> {
  @override
  void didUpdateWidget(OtpLimitDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.retryButton.isEnabled && !oldWidget.retryButton.isEnabled) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          widget.timer,
          Directionality.of(context),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final title = widget.title;
    final retryLabel = widget.retryLabel;
    final backLabel = widget.backLabel;
    final onRetry = widget.onRetry;
    final onBack = widget.onBack;
    return ProductFallbackWidth(
      width: DsSize.productSheetWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing16,
        children: [
          Center(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: scheme.error.withValues(alpha: DsState.badgeTint),
                shape: const CircleBorder(),
              ),
              child: SizedBox.square(
                dimension: DsSize.overlayIconBadge,
                child: Center(
                  child: DsIcon(
                    DsIcons.error,
                    size: DsSize.overlayStatusIcon,
                    color: scheme.error,
                  ),
                ),
              ),
            ),
          ),
          if (title != null && title.isNotEmpty)
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(color: scheme.onSurface),
              ),
            ),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          // Not live: it changes every second (see didUpdateWidget).
          Text(
            widget.timer,
            textAlign: TextAlign.center,
            style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if ((retryLabel != null &&
                  retryLabel.isNotEmpty &&
                  onRetry != null) ||
              (backLabel != null && backLabel.isNotEmpty && onBack != null))
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: DsSpacing.spacing8,
              children: [
                if (retryLabel != null &&
                    retryLabel.isNotEmpty &&
                    onRetry != null)
                  DsButton(
                    label: retryLabel,
                    loading: widget.retryButton.isLoading,
                    onPressed: widget.retryButton.isEnabled ? onRetry : null,
                  ),
                if (backLabel != null && backLabel.isNotEmpty && onBack != null)
                  DsButton(
                    label: backLabel,
                    onPressed: onBack,
                    type: DsButtonType.text,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
