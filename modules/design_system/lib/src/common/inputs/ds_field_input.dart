import 'dart:ui' show SemanticsValidationResult;

import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/forms/ds_form_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Figma text `Input` of a field: the platform text input without any
/// Material decoration (the component draws the Figma layers around it),
/// in `body/large`.
///
/// Semantics: named by [label], described by [hint] (the helper, error or
/// success message), marked invalid while [invalid] and required while
/// [required].
///
/// Keyboard action: [textInputAction] when set. Otherwise a single-line
/// input inside a `DsFormScope` takes Next or Done from the scope (Next
/// moves to the following field, Done submits the form); elsewhere it gets
/// the platform default (Done for one line, a new line for several).
///
/// Public only as the bare input of product components that draw their own
/// own frame around it (a message composer). Screens and
/// other product code use the composed fields (`DsTextField`,
/// `DsTextArea`, …), which add the label, supporting text and states.
class DsFieldInput extends StatelessWidget {
  const DsFieldInput({
    required this.controller,
    required this.focusNode,
    required this.availability,
    required this.label,
    required this.inputColor,
    required this.placeholderColor,
    this.placeholder,
    this.hint,
    this.invalid = false,
    this.required = false,
    this.expanded,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textDirection,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofocus = false,
    this.obscureText = false,
    this.inputFormatters,
    this.autofillHints,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.scrollPadding = defaultScrollPadding,
    super.key,
  });

  /// What stays visible around the caret when nothing else is asked for (the
  /// framework's default).
  static const defaultScrollPadding = EdgeInsets.all(DsSpacing.spacing20);

  final TextEditingController controller;
  final FocusNode focusNode;
  final DsFieldAvailability availability;
  final String label;
  final Color inputColor;
  final Color placeholderColor;
  final String? placeholder;
  final String? hint;
  final bool invalid;
  final bool required;

  /// Whether a popup list attached to the field is showing; null when the
  /// field has none.
  final bool? expanded;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextDirection? textDirection;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool autofocus;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;

  /// The space kept visible around the caret when the keyboard opens.
  final EdgeInsets scrollPadding;

  /// The number pads of iOS have no action key, so a field whose action
  /// ends or moves on (Done, Next, …) could never hide the keyboard or go to
  /// the next field. There it uses the number keyboard that has the key.
  TextInputType? _keyboardTypeFor(TextInputAction? action) {
    final type = keyboardType;
    final pad =
        type?.index == TextInputType.number.index ||
        type?.index == TextInputType.phone.index;
    final effective =
        action ??
        (maxLines == 1 ? TextInputAction.done : TextInputAction.newline);
    if (!pad ||
        effective == TextInputAction.newline ||
        effective == TextInputAction.none ||
        defaultTargetPlatform != TargetPlatform.iOS) {
      return type;
    }
    return const TextInputType.numberWithOptions(signed: true);
  }

  @override
  Widget build(BuildContext context) {
    final style = context.dsText.bodyLarge;
    final singleLine = maxLines == 1;
    final placeholder = this.placeholder;
    // A placeholder that only repeats the name is drawn, not read, so a
    // screen reader does not say the name twice.
    final repeatsLabel = placeholder == label;
    final scope = availability.isDisabled ? null : DsFormScope.maybeOf(context);

    return _FormScopeAction(
      scope: scope,
      focusNode: focusNode,
      action: textInputAction,
      scopeAction: textInputAction == null && singleLine,
      invalid: invalid,
      builder: (context, action, onEditingComplete) => Semantics(
        label: label,
        hint: hint,
        isRequired: required,
        expanded: expanded,
        validationResult: invalid
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: !availability.isDisabled,
          readOnly: availability.isReadOnly,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          keyboardType: _keyboardTypeFor(action),
          textInputAction: action,
          textCapitalization: textCapitalization,
          textDirection: textDirection,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          autofocus: autofocus,
          obscureText: obscureText,
          inputFormatters: inputFormatters,
          autofillHints: availability.isEnabled ? autofillHints : null,
          maxLength: maxLength,
          // The counter is the Figma `Counter` text under the field.
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          maxLines: obscureText ? 1 : maxLines,
          minLines: minLines,
          scrollPadding: scrollPadding,
          style: style?.copyWith(color: inputColor),
          cursorColor: context.dsColors.primary,
          decoration: InputDecoration(
            isCollapsed: true,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            counterText: '',
            hintText: repeatsLabel ? null : placeholder,
            hint: repeatsLabel
                ? ExcludeSemantics(
                    child: Text(
                      label,
                      maxLines: singleLine ? 1 : null,
                      overflow: singleLine ? TextOverflow.ellipsis : null,
                      style: style?.copyWith(color: placeholderColor),
                    ),
                  )
                : null,
            hintMaxLines: singleLine ? 1 : null,
            hintStyle: style?.copyWith(color: placeholderColor),
          ),
        ),
      ),
    );
  }
}

/// Registers [focusNode] with [scope] while built, with whether it shows an
/// error. When [scopeAction], hands the builder the action the scope gives
/// it, with the editing-complete callback that moves on or submits;
/// otherwise (or without a scope) it hands [action] and no callback, so the
/// field's own action or the platform default applies.
class _FormScopeAction extends StatefulWidget {
  const _FormScopeAction({
    required this.scope,
    required this.focusNode,
    required this.action,
    required this.scopeAction,
    required this.invalid,
    required this.builder,
  });

  final DsFormScopeState? scope;
  final FocusNode focusNode;
  final TextInputAction? action;
  final bool scopeAction;
  final bool invalid;
  final Widget Function(
    BuildContext context,
    TextInputAction? action,
    VoidCallback? onEditingComplete,
  )
  builder;

  @override
  State<_FormScopeAction> createState() => _FormScopeActionState();
}

class _FormScopeActionState extends State<_FormScopeAction> {
  @override
  void initState() {
    super.initState();
    widget.scope
      ?..register(widget.focusNode)
      ..reportError(widget.focusNode, invalid: widget.invalid);
  }

  @override
  void didUpdateWidget(_FormScopeAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.scope, widget.scope) ||
        !identical(oldWidget.focusNode, widget.focusNode)) {
      oldWidget.scope?.unregister(oldWidget.focusNode);
      widget.scope?.register(widget.focusNode);
    }
    widget.scope?.reportError(widget.focusNode, invalid: widget.invalid);
  }

  @override
  void dispose() {
    widget.scope?.unregister(widget.focusNode);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = widget.scope;
    if (scope == null || !widget.scopeAction) {
      return widget.builder(context, widget.action, null);
    }
    return ValueListenableBuilder<List<FocusNode>>(
      valueListenable: scope.order,
      builder: (context, _, _) => widget.builder(
        context,
        scope.actionFor(widget.focusNode),
        () => scope.advance(widget.focusNode),
      ),
    );
  }
}
