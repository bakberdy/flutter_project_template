import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_root.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_style.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_supporting.dart';
import 'package:design_system/src/common/inputs/internal/ds_range_limit_input.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_scale.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_track.dart';
import 'package:design_system/src/common/inputs/sliders/ds_number_range.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/RangeField` of page `01 — Base · Shared`: two whole-number
/// limits with a dual-thumb preview.
///
/// From top to bottom, 12 apart: [label] in `label/medium`
/// `On Surface Variant`; the two limit inputs ([startLabel], [endLabel]),
/// `Shared/TextField/Filled/Compact`, 16 apart and equally wide; the
/// preview track over [min]…[max]; the helper or error in `body/small`.
///
/// An input is read when it loses focus or on Enter, and [onChanged]
/// receives the typed range, also when it is invalid; an empty input is no
/// limit (null). Dragging a preview thumb writes its input at once. The
/// field validates itself: a limit outside [min]…[max] shows "Enter a value
/// from [min] to [max]" and rings that input; a minimum above the maximum
/// shows "The minimum must not be greater than the maximum" and rings both;
/// a text that is no whole number (a lone "-") shows "Enter a whole number"
/// first. [errorText] wins over all. An input the caller's [value] changes
/// while it is edited takes the caller's value when the edit ends. The
/// message replaces the helper; the texts are kept. The preview is
/// pointer-only; screen readers use the inputs.
class DsRangeField extends StatefulWidget {
  const DsRangeField({
    required this.label,
    required this.startLabel,
    required this.endLabel,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    this.helperText,
    this.errorText,
    this.availability = DsFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    this.endTextInputAction = TextInputAction.done,
    super.key,
  }) : assert(label != '', 'A range field needs a label'),
       assert(min < max, 'min must be below max');

  /// Figma `Label`.
  final String label;

  /// Labels of the two inputs, for example "От" and "До".
  final String startLabel;
  final String endLabel;

  /// The allowed values.
  final int min;
  final int max;

  final DsNumberRange value;
  final ValueChanged<DsNumberRange>? onChanged;

  /// Figma `Helper Text`.
  final String? helperText;

  /// Figma `Error Message`; overrides the field's own validation. Empty is
  /// no error.
  final String? errorText;

  /// Figma `Availability`; read-only is a code addition.
  final DsFieldAvailability availability;

  /// Focus node of the start input.
  final FocusNode? focusNode;

  /// Focuses the start input when the field appears.
  final bool autofocus;

  /// Keyboard action of the end input (the start input moves to it).
  final TextInputAction endTextInputAction;

  @override
  State<DsRangeField> createState() => _DsRangeFieldState();
}

class _DsRangeFieldState extends State<DsRangeField> {
  late final TextEditingController _start = TextEditingController(
    text: _text(widget.value.start),
  );
  late final TextEditingController _end = TextEditingController(
    text: _text(widget.value.end),
  );
  FocusNode? _ownStartFocus;
  final FocusNode _endFocus = FocusNode();

  FocusNode get _startFocus =>
      widget.focusNode ?? (_ownStartFocus ??= FocusNode());

  /// The range as last read from the inputs or given by the caller.
  late DsNumberRange _value = widget.value;

  /// A non-empty text that is no whole number ("-") was read.
  bool _startUnreadable = false;
  bool _endUnreadable = false;

  /// The caller changed the value while the input was being edited: the
  /// caller wins when the edit ends.
  bool _startStale = false;
  bool _endStale = false;

  static String _text(int? value) => value == null ? '' : '$value';

  @override
  void initState() {
    super.initState();
    _startFocus.addListener(_onFocus);
    _endFocus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(DsRangeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownStartFocus)?.removeListener(_onFocus);
      _startFocus.addListener(_onFocus);
    }
    if (widget.value != _value) _sync(widget.value);
  }

  /// Takes the caller's [value]; an input being edited is rewritten when
  /// its edit ends.
  void _sync(DsNumberRange value) {
    _value = value;
    if (_startFocus.hasFocus) {
      _startStale = true;
    } else {
      _start.text = _text(value.start);
      _startUnreadable = false;
    }
    if (_endFocus.hasFocus) {
      _endStale = true;
    } else {
      _end.text = _text(value.end);
      _endUnreadable = false;
    }
  }

  @override
  void dispose() {
    _startFocus.removeListener(_onFocus);
    _endFocus.removeListener(_onFocus);
    _start.dispose();
    _end.dispose();
    _ownStartFocus?.dispose();
    _endFocus.dispose();
    super.dispose();
  }

  /// Focus moved between, into or out of the inputs: read them (nothing
  /// changes when the texts are unchanged) and redraw the rings.
  void _onFocus() {
    if (!mounted) return;
    _commit();
    setState(() {});
  }

  /// Reads [controller]: null for empty or unreadable text (with
  /// `unreadable` set for the latter); a number is written back in its
  /// plain form ("007" → "7").
  static ({int? value, bool unreadable}) _read(
    TextEditingController controller,
  ) {
    final text = controller.text;
    if (text.isEmpty) return (value: null, unreadable: false);
    final value = int.tryParse(text);
    if (value == null) return (value: null, unreadable: true);
    if ('$value' != text) controller.text = '$value';
    return (value: value, unreadable: false);
  }

  /// Reads both inputs. [startDone] / [endDone]: that input's edit ended
  /// by Enter while it keeps the focus.
  void _commit({bool startDone = false, bool endDone = false}) {
    // The caller changed the value during an edit that has now ended.
    if (_startStale && (startDone || !_startFocus.hasFocus)) {
      _start.text = _text(_value.start);
      _startStale = false;
    }
    if (_endStale && (endDone || !_endFocus.hasFocus)) {
      _end.text = _text(_value.end);
      _endStale = false;
    }
    final start = _read(_start);
    final end = _read(_end);
    final next = DsNumberRange(start: start.value, end: end.value);
    final changed = next != _value;
    setState(() {
      _startUnreadable = start.unreadable;
      _endUnreadable = end.unreadable;
      _value = next;
    });
    if (changed) widget.onChanged?.call(next);
  }

  /// The preview's two values: empty limits at the domain edges, in order.
  List<double> get _previewValues {
    final min = widget.min;
    final max = widget.max;
    final start = (_value.start ?? min).clamp(min, max);
    final end = (_value.end ?? max).clamp(min, max);
    return start <= end
        ? [start.toDouble(), end.toDouble()]
        : [end.toDouble(), start.toDouble()];
  }

  void _onPreview(List<double> values) {
    final previous = _previewValues;
    final start = values[0].round();
    final end = values[1].round();
    // A reversed pair is rewritten in order; otherwise only the moved
    // limit, so an empty limit stays empty.
    final reversed = _value.checkWithin(widget.min, widget.max).reversed;
    if (reversed || start != previous[0].round()) _start.text = '$start';
    if (reversed || end != previous[1].round()) _end.text = '$end';
    _commit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DesignSystemLocalizations.of(context);
    final scheme = context.dsColors;
    final availability = widget.availability;
    final disabled = availability.isDisabled;
    final min = widget.min;
    final max = widget.max;
    final check = _value.checkWithin(min, max);
    final callerError = widget.errorText;

    final String? error;
    final bool startError;
    final bool endError;
    if (callerError != null && callerError.isNotEmpty) {
      error = callerError;
      startError = endError = true;
    } else if (_startUnreadable || _endUnreadable) {
      error = l10n.rangeFieldInvalid;
      startError = _startUnreadable;
      endError = _endUnreadable;
    } else if (check.startOutside || check.endOutside) {
      error = l10n.rangeFieldBounds(min, max);
      startError = check.startOutside;
      endError = check.endOutside;
    } else if (check.reversed) {
      error = l10n.rangeFieldOrder;
      startError = endError = true;
    } else {
      error = null;
      startError = endError = false;
    }
    final message = error ?? widget.helperText;
    final signed = min < 0;
    final onChanged = widget.onChanged;

    return DsFieldRoot(
      spacing: DsSpacing.spacing12,
      children: [
        _Dimmed(
          disabled: disabled,
          child: ExcludeSemantics(
            child: Text(
              widget.label,
              style: context.dsText.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: DsSpacing.spacing16,
          children: [
            Expanded(
              child: DsRangeLimitInput(
                label: widget.startLabel,
                semanticLabel: l10n.rangeFieldInput(
                  widget.label,
                  widget.startLabel,
                ),
                controller: _start,
                focusNode: _startFocus,
                availability: availability,
                error: startError,
                hint: message,
                signed: signed,
                textInputAction: TextInputAction.next,
                autofocus: widget.autofocus,
                onSubmitted: (_) => _commit(startDone: true),
              ),
            ),
            Expanded(
              child: DsRangeLimitInput(
                label: widget.endLabel,
                semanticLabel: l10n.rangeFieldInput(
                  widget.label,
                  widget.endLabel,
                ),
                controller: _end,
                focusNode: _endFocus,
                availability: availability,
                error: endError,
                hint: message,
                signed: signed,
                textInputAction: widget.endTextInputAction,
                onSubmitted: (_) => _commit(endDone: true),
              ),
            ),
          ],
        ),
        _Dimmed(
          disabled: disabled,
          child: DsSliderTrack(
            values: _previewValues,
            scale: DsSliderScale(
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
            ),
            availability: availability,
            look: DsSliderLook.preview,
            onChanged: onChanged == null ? null : _onPreview,
          ),
        ),
        if (message != null)
          DsFieldSupporting(
            message: message,
            kind: error != null
                ? DsSupportingKind.error
                : DsSupportingKind.helper,
            disabled: disabled,
          ),
      ],
    );
  }
}

/// The label and the preview at the disabled opacity (the inputs dim their
/// own content).
class _Dimmed extends StatelessWidget {
  const _Dimmed({required this.disabled, required this.child});

  final bool disabled;
  final Widget child;

  @override
  // Always the same tree, so the preview keeps its state when disabled.
  Widget build(BuildContext context) => Opacity(
    opacity: disabled ? DsState.disabledContent : DsState.opaque,
    child: child,
  );
}
