import 'dart:ui' show SemanticsValidationResult;

import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/internal/ds_action_spinner.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_owner.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_root.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_style.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_supporting.dart';
import 'package:design_system/src/common/inputs/internal/ds_otp_cell.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/OTP/Input`: a one-time code of [length] 4 or 6 digits shown in
/// cells that share the width, 12 apart and 64 high.
///
/// Behind the cells is one logical text input: a pasted or autofilled
/// (`oneTimeCode`) code fills every cell, the keyboard is numeric, leading
/// zeros are kept, backspace runs back across cells, extra and non-digit
/// characters are ignored. [onCompleted] fires only when every cell is
/// filled; an incomplete code is never submitted. The keyboard action is
/// always Done, and Done on a full code submits it ([onSubmitted], else
/// [onCompleted]). The code is kept on
/// error. While [loading] the input is blocked and a spinner shows.
class DsOtpInput extends StatefulWidget {
  const DsOtpInput({
    this.length = 6,
    this.label,
    this.controller,
    this.focusNode,
    this.helperText,
    this.errorText,
    this.loading = false,
    this.availability = DsFieldAvailability.enabled,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    super.key,
  }) : assert(length == 4 || length == 6, 'Figma `Length` is 4 or 6');

  /// Figma `Length`.
  final int length;

  /// Figma `Label`; also the accessible name of the code input. Null hides
  /// the label row.
  final String? label;

  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Figma `Helper Text`.
  final String? helperText;

  /// Error message; non-null is `Validation=Error`. Replaces the helper.
  final String? errorText;

  /// Figma `Async=Loading`: verification in progress.
  final bool loading;

  /// Figma `Availability`.
  final DsFieldAvailability availability;

  final bool autofocus;

  /// Every edit, with the digits so far.
  final ValueChanged<String>? onChanged;

  /// The full code, once all [length] digits are in.
  final ValueChanged<String>? onCompleted;

  /// The keyboard action (always Done) on a full code; [onCompleted] when
  /// null, so the Done key submits the code like the completion does. On an
  /// incomplete code the key does nothing and the keyboard stays open.
  final ValueChanged<String>? onSubmitted;

  @override
  State<DsOtpInput> createState() => _DsOtpInputState();
}

class _DsOtpInputState extends State<DsOtpInput> with DsFieldOwner<DsOtpInput> {
  @override
  TextEditingController? get widgetController => widget.controller;

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  FocusNode? _listenedFocus;
  TextEditingController? _sanitized;

  @override
  void initState() {
    super.initState();
    _bind();
    _scheduleSanitize();
  }

  @override
  void didUpdateWidget(DsOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bind();
    if (oldWidget.length != widget.length ||
        oldWidget.controller != widget.controller) {
      _scheduleSanitize();
    }
  }

  @override
  void dispose() {
    _listenedFocus?.removeListener(_onFocus);
    _sanitized?.removeListener(_sanitize);
    super.dispose();
  }

  /// Listens to the current focus node and controller, and only to them.
  void _bind() {
    final node = focusNode;
    if (!identical(node, _listenedFocus)) {
      _listenedFocus?.removeListener(_onFocus);
      _listenedFocus = node..addListener(_onFocus);
    }
    final current = controller;
    if (!identical(current, _sanitized)) {
      _sanitized?.removeListener(_sanitize);
      _sanitized = current..addListener(_sanitize);
    }
  }

  void _onFocus() => setState(() {});

  /// Digits only, at most [DsOtpInput.length].
  String _clean(String text) {
    final digits = text.replaceAll(RegExp(r'\D'), '');
    return digits.length > widget.length
        ? digits.substring(0, widget.length)
        : digits;
  }

  /// Text set in code is cut to the digits and the length; the hidden caret
  /// always stays at the end, so typing and backspace run through the cells
  /// in order.
  void _sanitize() {
    final value = controller.value;
    final clean = _clean(value.text);
    final end = TextSelection.collapsed(offset: clean.length);
    if (clean == value.text && value.selection == end) return;
    controller.value = TextEditingValue(text: clean, selection: end);
  }

  /// Outside build: the controller may belong to the caller.
  void _scheduleSanitize() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sanitize();
    });
  }

  void _onChanged(String code) {
    widget.onChanged?.call(code);
    if (code.length == widget.length) widget.onCompleted?.call(code);
  }

  void _onSubmitted(String code) {
    if (code.length != widget.length) return;
    (widget.onSubmitted ?? widget.onCompleted)?.call(code);
  }

  /// Keeps the keyboard open: the code is not done until every cell is
  /// filled, and the screen moves on once it is.
  void _onEditingComplete() {}

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final availability = widget.availability;
    final disabled = availability.isDisabled;
    final error = widget.errorText;
    final message = error ?? widget.helperText;
    final code = _clean(controller.text);
    final label = widget.label;
    final focused = focusNode.hasFocus && !disabled && !widget.loading;
    final current = code.length.clamp(0, widget.length - 1);
    final hidden = scheme.surface.withValues(alpha: 0);

    return DsFieldRoot(
      children: [
        if (label != null)
          ExcludeSemantics(
            child: Text(
              label,
              style: context.dsText.labelMedium?.copyWith(
                color: DsFieldStyle.supporting(
                  scheme,
                  kind: DsSupportingKind.helper,
                  disabled: disabled,
                ),
              ),
            ),
          ),
        Stack(
          children: [
            ExcludeSemantics(
              child: Row(
                spacing: DsSpacing.spacing12,
                children: [
                  for (var index = 0; index < widget.length; index++)
                    Expanded(
                      child: DsOtpCell(
                        digit: index < code.length ? code[index] : '',
                        focused: focused && index == current,
                        error: error != null && !disabled,
                        disabled: disabled,
                      ),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: Semantics(
                label: label,
                hint: message,
                validationResult: error != null && !disabled
                    ? SemanticsValidationResult.invalid
                    : SemanticsValidationResult.none,
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    cursorColor: hidden,
                    selectionColor: hidden,
                    selectionHandleColor: hidden,
                  ),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    enabled: !disabled,
                    readOnly: availability.isReadOnly || widget.loading,
                    autofocus: widget.autofocus,
                    showCursor: false,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    autocorrect: false,
                    enableSuggestions: false,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    onChanged: _onChanged,
                    onSubmitted: _onSubmitted,
                    onEditingComplete: _onEditingComplete,
                    style: context.dsText.bodyLarge?.copyWith(
                      color: hidden,
                    ),
                    decoration: const InputDecoration(
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (message != null)
          DsFieldSupporting(
            message: message,
            kind: error != null
                ? DsSupportingKind.error
                : DsSupportingKind.helper,
            disabled: disabled,
          ),
        if (widget.loading)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              container: true,
              label: DesignSystemLocalizations.of(context).actionLoading,
              child: SizedBox(
                height: DsSize.icon,
                child: DsActionSpinner(color: scheme.onSurface),
              ),
            ),
          ),
      ],
    );
  }
}
