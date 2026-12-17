import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';

/// Who wrote a `Product/Shared/MessageBubble`.
enum MessageDirection {
  /// Another member: `Surface Container High`, author shown, at the start.
  incoming,

  /// The signed-in user: `Primary`, delivery shown, at the end.
  outgoing,
}

/// Delivery of an outgoing message (BRQ-09 S1, A4). Figma `Outgoing Read`
/// is left out: an event chat has no per-message read state (BRQ-09 4.7;
/// decision M1).
enum MessageDelivery {
  /// On its way. `Clock`.
  sending(DsIcons.clock),

  /// Stored by the server. `Check`.
  sent(DsIcons.check),

  /// Not sent; kept in the chat with a retry (BRQ-09 A4). `Error`.
  failed(DsIcons.error);

  const MessageDelivery(this.icon);

  /// The 16 glyph after the time.
  final DsIcons icon;
}

/// `Product/Shared/MessageBubble`: one text message of an event chat
/// (BRQ-09; there is no private 1:1 chat).
///
/// Column padding 12 · 16, gap 4, Corner/Large, at most 280 wide (or the
/// available width); it places itself at the start ([MessageDirection
/// .incoming]) or the end ([MessageDirection.outgoing]) of its row.
/// Incoming (`Surface Container High`, `On Surface`): [author]
/// (`label/medium`) with the optional [authorLabel] (for example
/// «Организатор», BRQ-09 4.2), [message] (`body/large`), [time]
/// (`body/small`). Outgoing (`Primary`, `On Primary`): [message] and the
/// time row with the [delivery] glyph, announced as text. A failed message
/// shows the [retryLabel] text button under the bubble (decision M2); it
/// loads while [retryLoading].
///
/// [removed] shows the screen's «Сообщение удалено модератором» muted on
/// `Surface Container`, without delivery or actions (BRQ-09 A11). Links stay
/// plain text (R2). [onActions] opens report and block (BRQ-09 S2, S3) on
/// a long press, a secondary click (context menu) and, with a keyboard,
/// Shift+F10 or the context-menu key while the bubble has focus (it is
/// then a Tab stop with a 2 `Primary` focus ring); screen readers get it
/// as the long-press action «Действия с сообщением». A failed delivery is
/// announced as it happens (live region).
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.direction,
    required this.message,
    required this.time,
    this.author,
    this.authorLabel,
    this.delivery = MessageDelivery.sent,
    this.retryLabel,
    this.onRetry,
    this.retryLoading = false,
    this.removed = false,
    this.onActions,
    super.key,
  });

  final MessageDirection direction;

  /// Figma `Message`.
  final String message;

  /// Figma `Time`, for example «08:14».
  final String time;

  /// Figma `Author` (incoming only); «Удалённый пользователь» for a
  /// deleted account (BRQ-09 A11).
  final String? author;

  /// A Neutral status label after the author, for example «Организатор».
  final String? authorLabel;

  /// Delivery of an outgoing message.
  final MessageDelivery delivery;

  /// «Отправить повторно» (failed only); hidden without [onRetry].
  final String? retryLabel;
  final VoidCallback? onRetry;

  /// A resend started by the Retry button runs: the button stays under the
  /// bubble in its loading state (label hidden, spinner in its place, same
  /// size, taps ignored) instead of disappearing. Pair it with a
  /// [delivery] of [MessageDelivery.sending].
  final bool retryLoading;

  /// The message was removed by a moderator.
  final bool removed;

  /// Opens the report / block actions; null when the screen offers none
  /// (for example on own messages).
  final VoidCallback? onActions;

  bool get _outgoing => direction == MessageDirection.outgoing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final l10n = context.l10n;
    final outgoing = _outgoing && !removed;
    final author = _outgoing ? null : this.author;
    final authorLabel = this.authorLabel;
    final retryLabel = this.retryLabel;
    final onActions = removed ? null : this.onActions;
    final showRetry =
        outgoing &&
        (delivery == MessageDelivery.failed || retryLoading) &&
        retryLabel != null &&
        retryLabel.isNotEmpty &&
        onRetry != null;
    final Color fill;
    final Color content;
    if (removed) {
      fill = scheme.surfaceContainer;
      content = scheme.onSurfaceVariant;
    } else if (outgoing) {
      fill = scheme.primary;
      content = scheme.onPrimary;
    } else {
      fill = scheme.surfaceContainerHigh;
      content = scheme.onSurface;
    }
    final deliveryLabel = switch (delivery) {
      MessageDelivery.sending => l10n.messageSending,
      MessageDelivery.sent => l10n.messageSent,
      MessageDelivery.failed => l10n.messageFailed,
    };

    Widget bubble = DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: DsShape.shapeLarge),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.spacing16,
          vertical: DsSpacing.spacing12,
        ),
        child: Column(
          // Figma: the time row sits at the end of an outgoing bubble.
          crossAxisAlignment: outgoing
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: DsSpacing.spacing4,
          children: [
            if (author != null && author.isNotEmpty)
              Wrap(
                spacing: DsSpacing.spacing8,
                runSpacing: DsSpacing.spacing4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    author,
                    style: text.labelMedium?.copyWith(color: content),
                  ),
                  if (authorLabel != null && authorLabel.isNotEmpty)
                    DsStatusLabel(label: authorLabel),
                ],
              ),
            Text(message, style: text.bodyLarge?.copyWith(color: content)),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: DsSpacing.spacing8,
              children: [
                Flexible(
                  child: Text(
                    time,
                    style: text.bodySmall?.copyWith(color: content),
                  ),
                ),
                if (outgoing)
                  Semantics(
                    label: deliveryLabel,
                    liveRegion: delivery == MessageDelivery.failed,
                    child: DsIcon(
                      delivery.icon,
                      size: DsSize.iconSmall,
                      color: content,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (onActions != null) {
      bubble = _ActionsTarget(
        onActions: onActions,
        hint: l10n.messageActions,
        child: bubble,
      );
    }

    return Align(
      alignment: _outgoing
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: DsSize.messageBubbleMaxWidth,
        ),
        child: Column(
          crossAxisAlignment: _outgoing
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: DsSpacing.spacing4,
          children: [
            Semantics(container: true, child: bubble),
            if (showRetry)
              DsButton(
                label: retryLabel,
                onPressed: onRetry,
                loading: retryLoading,
                type: DsButtonType.text,
                size: DsButtonSize.small,
                expand: false,
              ),
          ],
        ),
      ),
    );
  }
}

/// Opens the message actions by long press, secondary click and, while
/// focused, Shift+F10 or the context-menu key; draws the focus ring.
class _ActionsTarget extends StatefulWidget {
  const _ActionsTarget({
    required this.onActions,
    required this.hint,
    required this.child,
  });

  final VoidCallback onActions;
  final String hint;
  final Widget child;

  @override
  State<_ActionsTarget> createState() => _ActionsTargetState();
}

class _ActionsTargetState extends State<_ActionsTarget> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.f10, shift: true):
          widget.onActions,
      const SingleActivator(LogicalKeyboardKey.contextMenu): widget.onActions,
    },
    child: Focus(
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: Semantics(
        hint: widget.hint,
        child: GestureDetector(
          onLongPress: widget.onActions,
          onSecondaryTap: widget.onActions,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: DsShape.shapeLarge.copyWith(
                side: _focused
                    ? BorderSide(
                        color: context.dsColors.primary,
                        width: DsFocus.width,
                      )
                    : BorderSide.none,
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}
