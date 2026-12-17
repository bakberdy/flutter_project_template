import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_options_overlay.dart';
import 'package:design_system/src/common/inputs/internal/ds_options_panel.dart';
import 'package:design_system/src/common/inputs/internal/ds_options_source.dart';
import 'package:design_system/src/common/inputs/internal/ds_picker_row.dart';
import 'package:design_system/src/common/inputs/internal/ds_suggest_field.dart';
import 'package:design_system/src/common/inputs/selection/ds_field_input_mode.dart';
import 'package:design_system/src/common/inputs/selection/ds_select_option.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/SelectField` (`Input Mode=Editable`) and
/// `Shared/SelectField/Picker` of page `01 — Base · Shared`: one value
/// from a list of [options].
///
/// Picker (the default): the picker row — label and helper or error at the
/// start, the value (or [placeholder]) in a pill at the end. A tap, Enter
/// or Space opens the list: from 840 dp window width a popover 280 wide
/// under the pill, at its end edge; below 840 a bottom sheet titled with
/// the label. Choosing a row closes the list and calls [onChanged];
/// Escape, a tap outside or back keeps the value; focus returns to the
/// row. Read-only shows the value and opens nothing.
///
/// Editable: `Shared/TextField/Filled/Compact` with a chevron; typing
/// filters the options under the field (↑ / ↓, Enter, Escape), leaving
/// the field restores the chosen label, an exact label chooses its option
/// and an emptied field clears the value ([emptyText] when nothing
/// matches).
///
/// [value] is the canonical value (null: Figma `Value=Empty`); `Default`
/// is a [value] the screen preselects.
class DsSelectField<T extends Object> extends StatefulWidget {
  const DsSelectField({
    required this.label,
    required this.options,
    this.value,
    this.onChanged,
    this.inputMode = DsFieldInputMode.picker,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.successText,
    this.emptyText,
    this.required = false,
    this.availability = DsFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    this.useRootNavigator = false,
    this.clearable = false,
    super.key,
  }) : assert(label != '', 'A select field needs a label');

  /// Figma `Label`; the accessible name and the bottom sheet's title.
  final String label;
  final List<DsSelectOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;

  /// Figma `Input Mode`.
  final DsFieldInputMode inputMode;

  /// Figma `Placeholder` ("Не выбрано"), shown without a value.
  final String? placeholder;

  /// Figma `Helper Text`.
  final String? helperText;

  /// Figma `Error Message`: `Validation=Error`.
  final String? errorText;

  /// Figma `Validation=Success` of the Editable set; ignored by Picker.
  final String? successText;

  /// Shown in the list when the typed text matches nothing (Editable) or
  /// there are no options (Picker; without it an empty Picker row does
  /// not open).
  final String? emptyText;

  /// Figma `Required`.
  final bool required;

  /// Figma `Availability`.
  final DsFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Opens the mobile bottom sheet above a nested navigator.
  final bool useRootNavigator;

  /// Picker: a clear button after the pill reports null.
  final bool clearable;

  @override
  State<DsSelectField<T>> createState() => _DsSelectFieldState<T>();
}

class _DsSelectFieldState<T extends Object> extends State<DsSelectField<T>> {
  bool _open = false;
  late final DsOptionsSource<T> _source = DsOptionsSource<T>(
    _snapshot(),
  );

  DsOptionsSnapshot<T> _snapshot() => (
    options: widget.options,
    selected: [?widget.value],
    status: null,
    statusText: null,
  );

  @override
  void dispose() {
    _source.dispose();
    super.dispose();
  }

  String? get _valueLabel {
    final value = widget.value;
    for (final option in widget.options) {
      if (option.value == value) return option.label;
    }
    return null;
  }

  Future<void> _openList(BuildContext anchor) async {
    setState(() => _open = true);
    final chosen = await DsOptionsOverlay.chooseOne<T>(
      anchor,
      title: widget.label,
      source: _source,
      emptyText: widget.emptyText,
      useRootNavigator: widget.useRootNavigator,
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (chosen != null && chosen != widget.value) {
      widget.onChanged?.call(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    _source.sync(_snapshot());
    if (widget.inputMode == DsFieldInputMode.editable) {
      return DsSuggestField<T>(
        label: widget.label,
        options: widget.options,
        value: widget.value,
        filterLocally: true,
        onChanged: widget.onChanged,
        emptyText: widget.emptyText,
        placeholder: widget.placeholder,
        helperText: widget.helperText,
        errorText: widget.errorText,
        successText: widget.successText,
        required: widget.required,
        availability: widget.availability,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
      );
    }
    return DsPickerRow(
      label: widget.label,
      valueText: _valueLabel,
      placeholder: widget.placeholder,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      availability: widget.availability,
      open: _open,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      // Without options the list opens only to say so ([emptyText]).
      onOpen: widget.options.isEmpty && widget.emptyText == null
          ? null
          : _openList,
      onClear: widget.clearable ? () => widget.onChanged?.call(null) : null,
    );
  }
}
