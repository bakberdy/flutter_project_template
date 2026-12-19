import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_digit_mask_formatter.dart';
import 'package:design_system/src/common/inputs/internal/ds_editable_field.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:material_ui/material_ui.dart';

/// What [DsParsedField.parse] made of the text: a value or the error
/// message to show.
typedef DsParseResult<V> = ({V? value, String? error});

/// The masked Date, DateRange and Time fields: digits typed under [mask],
/// with the icon of the picker ([trailingIcon]) at the end.
///
/// A complete text is read at once; a text that reads is reported through
/// [onChanged] and calls [onCompleted] (the owner moves the focus on). A
/// text that is not complete yet, or that [parse] cannot read, has no
/// value: the value is reported as null, so a form never submits a date
/// that its field does not show. The error of an unreadable text shows when
/// the text is complete or the field loses focus, and the text stays (the
/// caller's [errorText] wins). When the owner keeps a value the user
/// emptied, the field shows it again on blur.
///
/// The text is selected when the field gets the focus, so typing replaces
/// it. The icon button calls [openPicker] with the control's context and
/// the current value; a picked value replaces the text, and a dismissed
/// picker reads typed text not yet read. Outside changes of [value] update
/// the text while the field is not being edited.
class DsParsedField<V extends Object> extends StatefulWidget {
  const DsParsedField({
    required this.label,
    required this.value,
    required this.format,
    required this.parse,
    required this.openPicker,
    required this.pickerLabel,
    required this.trailingIcon,
    required this.mask,
    required this.placeholder,
    this.onCompleted,
    this.onChanged,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.availability = DsFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final V? value;
  final String Function(V value) format;
  final DsParseResult<V> Function(BuildContext context, String text) parse;
  final Future<V?> Function(BuildContext anchor, V? current) openPicker;

  /// Accessible name of the picker button.
  final String pickerLabel;

  /// The icon of the picker button.
  final DsIcons trailingIcon;

  /// A pattern of [DsDigitMaskFormatter].
  final String mask;

  /// A complete typed text was read into a value.
  final VoidCallback? onCompleted;
  final ValueChanged<V?>? onChanged;
  final String placeholder;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;
  final DsFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<DsParsedField<V>> createState() => _DsParsedFieldState<V>();
}

class _DsParsedFieldState<V extends Object> extends State<DsParsedField<V>> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _controlKey = GlobalKey();
  FocusNode? _ownFocusNode;

  /// The message of the last text that could not be read.
  String? _parseError;
  bool _edited = false;
  bool _picking = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _showValue();
    _focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(DsParsedField<V> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocus);
      _focusNode.addListener(_onFocus);
    }
    // An unreadable text was reported as null and stays with its error.
    final unread = widget.value == null && _parseError != null;
    if (oldWidget.value != widget.value && !_edited && !unread) {
      _parseError = null;
      _showValue();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    _ownFocusNode?.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _showValue() {
    final value = widget.value;
    _controller.text = value == null ? '' : widget.format(value);
  }

  void _onFocus() {
    if (_focusNode.hasFocus) {
      // The text is typed anew: the first digit replaces what is there
      // (an end prefilled after the start, for example).
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    }
    if (!_focusNode.hasFocus && _edited && !_picking) _read();
    if (mounted) setState(() {});
  }

  /// Reads the text; true when it made a value.
  bool _read() {
    _edited = false;
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _parseError = null);
      _reportNone();
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreKept());
      return false;
    }
    final result = widget.parse(context, text);
    final value = result.value;
    if (value == null) {
      setState(() => _parseError = result.error);
      _reportNone();
      return false;
    }
    final shown = widget.format(value);
    setState(() {
      _parseError = null;
      if (_controller.text != shown) _controller.text = shown;
    });
    if (value != widget.value) widget.onChanged?.call(value);
    return true;
  }

  void _reportNone() {
    if (widget.value != null) widget.onChanged?.call(null);
  }

  /// An emptied field whose owner kept the value shows it again.
  void _restoreKept() {
    if (!mounted || _edited || _focusNode.hasFocus) return;
    if (widget.value != null && _controller.text.isEmpty) _showValue();
  }

  void _onTextChanged(String text) {
    _edited = true;
    if (_parseError != null) setState(() => _parseError = null);
    if (text.length != widget.mask.length) {
      _reportNone();
      return;
    }
    // A digit replaced inside the text leaves the focus where it is.
    final atEnd = _controller.selection.extentOffset == text.length;
    if (_read() && atEnd) widget.onCompleted?.call();
  }

  Future<void> _pick() async {
    final anchor = _controlKey.currentContext;
    if (anchor == null) return;
    var current = widget.value;
    if (_edited && _controller.text.trim().isNotEmpty) {
      current = widget.parse(context, _controller.text.trim()).value ?? current;
    }
    _picking = true;
    final V? result;
    try {
      result = await widget.openPicker(anchor, current);
    } finally {
      _picking = false;
    }
    final picked = result;
    if (!mounted) return;
    if (picked == null) {
      // Dismissed: the typed text is read as if the field had lost focus.
      if (_edited && !_focusNode.hasFocus) _read();
      return;
    }
    setState(() {
      _edited = false;
      _parseError = null;
      _controller.text = widget.format(picked);
    });
    if (picked != widget.value) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) => DsEditableField(
    label: widget.label,
    controller: _controller,
    focusNode: _focusNode,
    controlKey: _controlKey,
    availability: widget.availability,
    placeholder: widget.placeholder,
    helperText: widget.helperText,
    errorText: widget.errorText ?? _parseError,
    successText: widget.successText,
    required: widget.required,
    trailingIcon: widget.trailingIcon,
    trailingLabel: widget.pickerLabel,
    onTrailingPressed: _pick,
    onChanged: _onTextChanged,
    onSubmitted: (_) {
      if (_edited) _read();
    },
    inputFormatters: [DsDigitMaskFormatter(widget.mask)],
    // No action of its own: Done alone, Next or Done in a `DsFormScope`.
    keyboardType: TextInputType.number,
    autofocus: widget.autofocus,
  );
}
