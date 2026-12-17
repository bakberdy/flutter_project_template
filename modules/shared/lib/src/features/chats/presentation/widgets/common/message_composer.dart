import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// `Product/Shared/MessageComposer`: the text input of an event chat
/// (BRQ-09 S1; text only, so Figma's attach button and `Value=Attachment`
/// are left out, decision M6).
///
/// Row padding 8, gap 4 on `Surface` under an `Outline Variant` line: the
/// input pill (`Surface Container High`, Corner/Full, padding 12 · 16,
/// `body/large`, grows to [maxLines] lines) named by [placeholder], and
/// the `Primary` send button (Figma node `61243:4907`: an upward chevron,
/// `Expand Less`, the same in both directions), enabled only
/// while [enabled], not [sending], [controller] holds non-blank text and
/// [onSend] is given. On the web and desktop, Enter sends (same gate) and
/// Shift+Enter starts a new line; on phones Enter is a new line.
///
/// [enabled] false is `Availability=Disabled` (38 %): the input turns
/// read-only — still focusable, selectable and copyable, so a draft stays
/// readable — sending is off, and [disabledReason] (for example «Чат
/// закрыт», BRQ-09 AC5, or the restriction of A7) shows at full contrast
/// on its own line under the row, also when the field holds text.
/// [counterText] is the screen's counter under the row (A5: more than
/// 2 000 characters), in `Error` while [counterError]. The screen keeps
/// the text, counts and limits; nothing is validated here.
///
/// Stateful only to own a focus node when the caller passes none (swapping
/// [focusNode] at runtime is supported). Without a width bound the composer
/// takes the Figma 560.
class MessageComposer extends StatefulWidget {
  const MessageComposer({
    required this.controller,
    required this.placeholder,
    required this.onSend,
    this.focusNode,
    this.sending = false,
    this.enabled = true,
    this.disabledReason,
    this.counterText,
    this.counterError = false,
    super.key,
  }) : assert(placeholder != '', 'The input needs a name');

  /// Lines the input grows to before it scrolls.
  static const int maxLines = 5;

  final TextEditingController controller;

  /// Figma `Placeholder` («Написать сообщение»), also the input's name.
  final String placeholder;

  /// Sends [controller]'s text; null disables sending.
  final VoidCallback? onSend;
  final FocusNode? focusNode;

  /// Figma `Async=Sending`.
  final bool sending;

  /// Figma `Availability`.
  final bool enabled;

  /// Why the chat cannot be written to; shown while not [enabled].
  final String? disabledReason;

  /// For example «2 014 / 2 000».
  final String? counterText;
  final bool counterError;

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void didUpdateWidget(MessageComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The caller now owns the focus node: drop ours.
    if (widget.focusNode != null && _ownFocusNode != null) {
      _ownFocusNode?.dispose();
      _ownFocusNode = null;
    }
  }

  @override
  void dispose() {
    _ownFocusNode?.dispose();
    super.dispose();
  }

  bool get _canSend =>
      widget.enabled &&
      !widget.sending &&
      widget.onSend != null &&
      widget.controller.text.trim().isNotEmpty;

  void _send() {
    if (_canSend) widget.onSend?.call();
  }

  void _newLine() {
    final value = widget.controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    widget.controller.value = value.replaced(selection, '\n');
  }

  static bool get _hardwareKeyboard =>
      kIsWeb ||
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => true,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final enabled = widget.enabled;
    final counterText = widget.counterText;
    final disabledReason = enabled ? null : widget.disabledReason;
    Widget input = DsFieldInput(
      controller: widget.controller,
      focusNode: _focusNode,
      availability: enabled
          ? DsFieldAvailability.enabled
          : DsFieldAvailability.readOnly,
      label: widget.placeholder,
      placeholder: widget.placeholder,
      hint: disabledReason ?? counterText,
      invalid: widget.counterError,
      inputColor: scheme.onSurface,
      placeholderColor: scheme.onSurfaceVariant,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
      maxLines: MessageComposer.maxLines,
      minLines: 1,
    );
    if (_hardwareKeyboard && enabled) {
      input = CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): _send,
          const SingleActivator(LogicalKeyboardKey.numpadEnter): _send,
          const SingleActivator(LogicalKeyboardKey.enter, shift: true):
              _newLine,
        },
        child: input,
      );
    }
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: DsSpacing.spacing4,
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerHigh,
              shape: DsShape.shapeFull,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DsSpacing.spacing16,
                vertical: DsSpacing.spacing12,
              ),
              child: input,
            ),
          ),
        ),
        ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => DsIconButton(
            icon: DsIcons.expandLess,
            semanticLabel: context.l10n.messageSend,
            loading: widget.sending,
            onPressed: _canSend ? _send : null,
          ),
        ),
      ],
    );
    return ProductFallbackWidth(
      width: DsSize.productPanelWidth,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing4,
            children: [
              if (enabled)
                row
              else
                Opacity(opacity: DsState.disabledContent, child: row),
              if (disabledReason != null && disabledReason.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsSpacing.spacing16,
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      disabledReason,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              if (counterText != null && counterText.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsSpacing.spacing16,
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      counterText,
                      textAlign: TextAlign.end,
                      style: text.bodySmall?.copyWith(
                        color: widget.counterError
                            ? scheme.error
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
