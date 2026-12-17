import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// Figma `Layout` of `Product/Shared/OTPLimitDialog`.
enum OtpLimitLayout {
  /// Mobile: the content of a `DsBottomSheet` with its own title and
  /// the Retry / Back buttons.
  panel,

  /// Desktop: the slot of a `DsDialog`, which gives the title and the
  /// actions; only the badge, message and timer.
  content,
}

/// `Product/Shared/OTPLimitDialog`: the limit state of sign-in by SMS code
/// (BRQ-01 R8, A8, A11: too many wrong codes or code requests; the exact
/// retry time is shown).
///
/// Content only (decision C1): the sheet or dialog gives the surface and
/// handle. Centred column gap 16: the 64 `Error` badge (12 % tint) with the
/// 28 `Error` glyph, [title] (`headline/small`, panel only, a header),
/// [message] (`body/medium`) and [timer] (`label/large`), both `On Surface
/// Variant`, wrapping, never truncated. In the panel layout the full-width
/// `Button/Primary` [retryLabel] is enabled only when [ready] (the Figma
/// `State=Ready`), and the `Button/Text` [backLabel] returns to the phone
/// number. The screen ticks [timer] from the server time and decides
/// [ready]; the copy is the screen's (decision O1).
///
/// Announcements: [timer] is not a live region (it changes every second);
/// when [ready] turns true the dialog announces the new [timer] text once.
/// The `content` layout asserts that no title or action is passed (the
/// dialog gives them). Without a width bound it takes the Figma 392.
class OtpLimitDialog extends StatefulWidget {
  const OtpLimitDialog({
    required this.message,
    required this.timer,
    this.layout = OtpLimitLayout.panel,
    this.title,
    this.ready = false,
    this.retryLabel,
    this.onRetry,
    this.backLabel,
    this.onBack,
    super.key,
  }) : assert(
         layout == OtpLimitLayout.panel ||
             (title == null &&
                 retryLabel == null &&
                 onRetry == null &&
                 backLabel == null &&
                 onBack == null),
         'The content layout has no title or actions: DsDialog gives them',
       );

  final OtpLimitLayout layout;

  /// For example «Слишком много попыток» (panel only).
  final String? title;

  /// Figma `Message`.
  final String message;

  /// Figma `Timer`, for example «Повторить через 59:12».
  final String timer;

  /// Figma `State=Ready`: the wait is over.
  final bool ready;

  /// «Повторить» (panel only); hidden without [onRetry].
  final String? retryLabel;
  final VoidCallback? onRetry;

  /// «Назад к вводу номера» (panel only); hidden without [onBack].
  final String? backLabel;
  final VoidCallback? onBack;

  @override
  State<OtpLimitDialog> createState() => _OtpLimitDialogState();
}

class _OtpLimitDialogState extends State<OtpLimitDialog> {
  @override
  void didUpdateWidget(OtpLimitDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ready && !oldWidget.ready) {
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
    final panel = widget.layout == OtpLimitLayout.panel;
    final title = panel ? widget.title : null;
    final retryLabel = panel ? widget.retryLabel : null;
    final backLabel = panel ? widget.backLabel : null;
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
                    onPressed: widget.ready ? onRetry : null,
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
