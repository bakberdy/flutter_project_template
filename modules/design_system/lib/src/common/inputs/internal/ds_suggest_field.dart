import 'dart:async';

import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_editable_field.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_dropdown.dart';
import 'package:design_system/src/common/inputs/internal/ds_option_row.dart';
import 'package:design_system/src/common/inputs/internal/ds_option_status.dart';
import 'package:design_system/src/common/inputs/selection/ds_select_option.dart';
import 'package:design_system/src/common/search/internal/ds_search_dropdown.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The editable single choice of `Shared/SelectField` and `Shared/Combobox`
/// (`Input Mode=Editable`): an editable field whose suggestions open under
/// the control, above the page, as wide as the control, 4 below it.
///
/// Focus and typing open the list; typing reports the query
/// ([onQueryChanged]); with [filterLocally] the field filters [options]
/// by label itself (contains, case-insensitive), otherwise the caller
/// passes the matching [options] with [status]. ↑ / ↓ move the highlight (wrapping, announced), Enter or
/// a tap chooses, Escape closes; the chevron button opens and closes the
/// whole list. When the field loses focus the list closes and the text
/// goes back to the chosen option's label; a text equal to an option's
/// label chooses it, an emptied text clears the value. The number of
/// shown rows is announced when it changes.
class DsSuggestField<T extends Object> extends StatefulWidget {
  const DsSuggestField({
    required this.label,
    required this.options,
    required this.value,
    required this.filterLocally,
    this.valueLabel,
    this.onChanged,
    this.onQueryChanged,
    this.status,
    this.statusText,
    this.emptyText,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.availability = DsFieldAvailability.enabled,
    this.leadingIcon,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final List<DsSelectOption<T>> options;
  final T? value;
  final bool filterLocally;

  /// The label of [value] when it is not among [options] (remote results).
  final String? valueLabel;
  final ValueChanged<T?>? onChanged;
  final ValueChanged<String>? onQueryChanged;

  /// Loading or error replaces the rows with [statusText].
  final DsOptionStatusKind? status;
  final String? statusText;

  /// Shown when a typed query matches nothing.
  final String? emptyText;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;
  final DsFieldAvailability availability;
  final DsIcons? leadingIcon;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<DsSuggestField<T>> createState() => _DsSuggestFieldState<T>();
}

class _DsSuggestFieldState<T extends Object> extends State<DsSuggestField<T>> {
  final TextEditingController _controller = TextEditingController();
  FocusNode? _ownFocusNode;
  final OverlayPortalController _portal = OverlayPortalController();
  final Object _tapGroup = Object();

  bool _open = false;

  /// Whether the text is a query typed since the last choice (the list is
  /// filtered by it) rather than the chosen option's label.
  bool _typed = false;
  int? _highlight;
  int? _announcedCount;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  late final Map<Type, Action<Intent>> _actions = {
    // ↓ and ↑ open a closed list; only an enabled field takes them.
    _NextIntent: _FieldAction<_NextIntent>(
      enabled: () =>
          widget.availability.isEnabled && (_rows.isNotEmpty || !_open),
      onInvoke: () => _move(1),
    ),
    _PreviousIntent: _FieldAction<_PreviousIntent>(
      enabled: () =>
          widget.availability.isEnabled && (_rows.isNotEmpty || !_open),
      onInvoke: () => _move(-1),
    ),
    _SelectIntent: _FieldAction<_SelectIntent>(
      enabled: () => _open && _highlight != null,
      onInvoke: () {
        final index = _highlight;
        final rows = _rows;
        if (index != null && index < rows.length) _choose(rows[index]);
      },
    ),
    _CloseIntent: _FieldAction<_CloseIntent>(
      enabled: () => _open,
      onInvoke: _close,
    ),
  };

  static const Map<ShortcutActivator, Intent> _shortcuts = {
    SingleActivator(LogicalKeyboardKey.arrowDown): _NextIntent(),
    SingleActivator(LogicalKeyboardKey.arrowUp): _PreviousIntent(),
    SingleActivator(LogicalKeyboardKey.enter): _SelectIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): _SelectIntent(),
    SingleActivator(LogicalKeyboardKey.escape): _CloseIntent(),
  };

  @override
  void initState() {
    super.initState();
    _controller.text = _labelOf(widget.value) ?? '';
    _focusNode.addListener(_onFocus);
    _portal.show();
  }

  @override
  void didUpdateWidget(DsSuggestField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocus);
      _focusNode.addListener(_onFocus);
    }
    if (!_typed &&
        (oldWidget.value != widget.value ||
            oldWidget.valueLabel != widget.valueLabel ||
            !listEquals(oldWidget.options, widget.options))) {
      _controller.text = _labelOf(widget.value) ?? '';
    }
    if (!listEquals(oldWidget.options, widget.options) ||
        oldWidget.status != widget.status) {
      _highlight = null;
      _scheduleAnnouncement();
    }
    if (!widget.availability.isEnabled) _open = false;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    _ownFocusNode?.dispose();
    _controller.dispose();
    super.dispose();
  }

  String? _labelOf(T? value) {
    if (value == null) return null;
    for (final option in widget.options) {
      if (option.value == value) return option.label;
    }
    return widget.valueLabel;
  }

  /// The options the list shows.
  List<DsSelectOption<T>> get _visible {
    if (!widget.filterLocally || !_typed) return widget.options;
    final query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) return widget.options;
    return [
      for (final option in widget.options)
        if (option.label.toLowerCase().contains(query)) option,
    ];
  }

  /// Whether the user typed a query (not the chosen option's label).
  bool get _hasQuery => _typed && _controller.text.trim().isNotEmpty;

  bool get _hasStatus =>
      widget.status == DsOptionStatusKind.loading ||
      widget.status == DsOptionStatusKind.error;

  /// Rows the keyboard can reach.
  List<DsSelectOption<T>> get _rows => !_open || _hasStatus
      ? const []
      : [
          for (final option in _visible)
            if (option.enabled) option,
        ];

  /// Whether the dropdown has something to show.
  bool get _showing {
    if (!_open) return false;
    if (_hasStatus) return widget.statusText != null;
    return _visible.isNotEmpty || (widget.emptyText != null && _hasQuery);
  }

  void _onFocus() {
    if (!_focusNode.hasFocus) {
      _commit();
    } else if (widget.availability.isEnabled && !_open) {
      _open = true;
      _scheduleAnnouncement();
    }
    if (mounted) setState(() {});
  }

  /// The text after the field loses focus: a matching label chooses its
  /// option; an empty text clears; otherwise the chosen label returns.
  void _commit() {
    _open = false;
    _highlight = null;
    _announcedCount = null;
    if (!_typed) return;
    _typed = false;
    final text = _controller.text.trim().toLowerCase();
    if (text.isEmpty) {
      if (widget.value != null) widget.onChanged?.call(null);
      _controller.text = '';
      return;
    }
    for (final option in widget.options) {
      if (option.enabled && option.label.toLowerCase() == text) {
        _controller.text = option.label;
        if (option.value != widget.value) widget.onChanged?.call(option.value);
        return;
      }
    }
    _controller.text = _labelOf(widget.value) ?? '';
  }

  void _onChanged(String text) {
    setState(() {
      _typed = true;
      _open = true;
      _highlight = null;
    });
    widget.onQueryChanged?.call(text);
    _scheduleAnnouncement();
  }

  void _toggle() {
    if (!widget.availability.isEnabled) return;
    setState(() {
      _open = !_open;
      _highlight = null;
      _announcedCount = null;
    });
    if (_open) {
      _focusNode.requestFocus();
      _scheduleAnnouncement();
    }
  }

  void _move(int step) {
    if (!_open) {
      _toggle();
      return;
    }
    final rows = _rows;
    if (rows.isEmpty) return;
    final current = _highlight;
    final next = current == null
        ? (step > 0 ? 0 : rows.length - 1)
        : (current + step) % rows.length;
    setState(() => _highlight = next);
    _announce(rows[next].label);
  }

  void _choose(DsSelectOption<T> option) {
    if (!option.enabled) return;
    setState(() {
      _controller.text = option.label;
      _controller.selection = TextSelection.collapsed(
        offset: option.label.length,
      );
      _typed = false;
      _open = false;
      _highlight = null;
      _announcedCount = null;
    });
    if (option.value != widget.value) widget.onChanged?.call(option.value);
  }

  void _close() => setState(() {
    _open = false;
    _highlight = null;
    _announcedCount = null;
  });

  void _announce(String text) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      ),
    );
  }

  /// Announces the number of rows once the frame with the new list is
  /// built (only while the list is open, once per count).
  void _scheduleAnnouncement() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_open || _hasStatus) return;
      final count = _visible.length;
      if (count == _announcedCount) return;
      _announcedCount = count;
      _announce(DesignSystemLocalizations.of(context).comboboxResults(count));
    });
  }

  @override
  Widget build(BuildContext context) {
    final showing = _showing && widget.availability.isEnabled;
    final visible = _visible;
    final rows = _rows;
    final index = _highlight;
    final highlighted = index == null || index >= rows.length
        ? null
        : rows[index];
    final status = widget.status;
    final statusText = widget.statusText;
    final emptyText = widget.emptyText;

    final field = TapRegion(
      groupId: _tapGroup,
      onTapOutside: (_) {
        if (_open) _close();
      },
      child: Shortcuts(
        shortcuts: _shortcuts,
        child: Actions(
          actions: _actions,
          child: DsEditableField(
            label: widget.label,
            controller: _controller,
            focusNode: _focusNode,
            availability: widget.availability,
            placeholder: widget.placeholder,
            helperText: widget.helperText,
            errorText: widget.errorText,
            successText: widget.successText,
            required: widget.required,
            leadingIcon: widget.leadingIcon,
            expanded: widget.availability.isEnabled ? showing : null,
            trailingLabel: DesignSystemLocalizations.of(
              context,
            ).fieldShowOptions,
            onTrailingPressed: _toggle,
            onChanged: _onChanged,
            autofocus: widget.autofocus,
          ),
        ),
      ),
    );

    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _portal,
      overlayChildBuilder: (context, info) => showing
          ? DsSearchDropdown(
              info: info,
              gap: DsSpacing.spacing4,
              child: TapRegion(
                groupId: _tapGroup,
                child: TextFieldTapRegion(
                  child: DsFieldDropdown(
                    children: [
                      if (_hasStatus && status != null && statusText != null)
                        DsOptionStatus(
                          kind: status,
                          text: statusText,
                        )
                      else if (visible.isEmpty &&
                          emptyText != null &&
                          _hasQuery)
                        DsOptionStatus(
                          kind: DsOptionStatusKind.empty,
                          text: emptyText,
                        )
                      else
                        for (final option in visible)
                          DsOptionRow(
                            label: option.label,
                            description: option.description,
                            selected: option.value == widget.value,
                            enabled: option.enabled,
                            highlighted: identical(option, highlighted),
                            onTap: () => _choose(option),
                          ),
                    ],
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
      child: field,
    );
  }
}

class _NextIntent extends Intent {
  const _NextIntent();
}

class _PreviousIntent extends Intent {
  const _PreviousIntent();
}

class _SelectIntent extends Intent {
  const _SelectIntent();
}

class _CloseIntent extends Intent {
  const _CloseIntent();
}

/// Consumes its key only while [enabled], so the keys reach the text field
/// when the list has nothing to do with them.
class _FieldAction<I extends Intent> extends Action<I> {
  _FieldAction({required this.enabled, required this.onInvoke});

  final bool Function() enabled;
  final VoidCallback onInvoke;

  @override
  bool isEnabled(I intent) => enabled();

  @override
  bool consumesKey(I intent) => isEnabled(intent);

  @override
  Object? invoke(I intent) {
    onInvoke();
    return null;
  }
}
