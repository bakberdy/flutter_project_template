import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_scale.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// How a [DsSliderTrack] is drawn.
enum DsSliderLook {
  /// `Slider hit area` of `Shared/Slider` and `Shared/RangeSlider`:
  /// `Surface Container Highest` track with square ends, `Primary` thumbs.
  standard,

  /// `Range slider` of `Shared/RangeField`: `Outline Variant` track with
  /// round ends, `Primary` thumbs with an inner `Surface` stroke.
  preview,
}

/// The `Slider hit area` shared by `Shared/Slider`, `Shared/RangeSlider`
/// and the `Shared/RangeField` preview: a 4 dp track with the selected
/// range and one or two thumbs, in a row at least 48 high that fills its
/// width (320 without a width bound). Supports intrinsic sizing.
///
/// The track is inset by half the 48 dp thumb target on both sides, so
/// every thumb target lies inside the component and stays hittable;
/// [values] (clamped into the scale) map onto it from [scale]'s `min`
/// (start side, right in RTL) to `max`. The thumbs always show [values]:
/// a parent that clamps or rejects a change is drawn as it decides. With
/// one value the selected range runs from the start to the thumb; with two
/// it runs between them.
///
/// A tap moves the nearest thumb there; a horizontal drag moves it
/// continuously. Two thumbs never cross. Each thumb is a focus stop with
/// arrow, Page Up / Page Down, Home and End keys and an adjustable
/// semantics node named by [thumbLabels]; without labels the track is
/// pointer-only and excluded from semantics and focus.
class DsSliderTrack extends StatefulWidget {
  const DsSliderTrack({
    required this.values,
    required this.scale,
    required this.onChanged,
    required this.availability,
    this.look = DsSliderLook.standard,
    this.onChangeStart,
    this.onChangeEnd,
    this.thumbLabels,
    this.formatValue,
    this.hint,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(
         values.length == 1 || values.length == 2,
         'A slider has one or two thumbs',
       ),
       assert(
         thumbLabels == null ||
             (thumbLabels.length == values.length && formatValue != null),
         'Each thumb needs a label and the values a formatter',
       );

  final List<double> values;
  final DsSliderScale scale;

  /// Called with all values when a thumb moves; null keeps them.
  final ValueChanged<List<double>>? onChanged;
  final ValueChanged<List<double>>? onChangeStart;
  final ValueChanged<List<double>>? onChangeEnd;
  final DsFieldAvailability availability;
  final DsSliderLook look;

  /// Accessible names of the thumbs; null excludes the track from
  /// semantics and focus.
  final List<String>? thumbLabels;
  final String Function(double value)? formatValue;

  /// Read with every thumb, for example the helper text.
  final String? hint;

  /// Focus node of the first thumb.
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<DsSliderTrack> createState() => _DsSliderTrackState();
}

class _DsSliderTrackState extends State<DsSliderTrack> {
  /// The thumb a pointer holds.
  int? _active;

  /// A drag started on two equal thumbs: the direction decides which.
  bool _tie = false;

  /// A pointer interaction sent `onChangeStart` and owes `onChangeEnd`.
  bool _started = false;

  /// The values last sent to `onChanged` in this interaction, for
  /// `onChangeEnd` (the caller may not have rebuilt yet).
  List<double>? _sent;

  late List<bool> _focused = List.filled(widget.values.length, false);

  bool get _adjustable =>
      widget.availability.isEnabled && widget.onChanged != null;

  static const double _inset = DsSize.touchTargetMobile / 2;

  /// The caller's values clamped into the scale and in order, so bounds
  /// are always `lower ≤ upper`, even with asserts stripped.
  List<double> get _values {
    final scale = widget.scale;
    final values = [for (final v in widget.values) scale.clamp(v)];
    if (values.length == 2 && values[0] > values[1]) {
      return [values[1], values[0]];
    }
    return values;
  }

  @override
  void didUpdateWidget(DsSliderTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values.length != widget.values.length) {
      _focused = List.filled(widget.values.length, false);
    }
    if (!_adjustable && (_active != null || _tie || _started)) {
      _closeLater(widget.onChangeEnd ?? oldWidget.onChangeEnd);
    }
  }

  @override
  void dispose() {
    _closeLater(widget.onChangeEnd);
    super.dispose();
  }

  /// Ends a pointer interaction cut short (the slider became disabled or
  /// left the tree): `onChangeEnd` after the frame, so the caller may set
  /// state.
  void _closeLater(ValueChanged<List<double>>? onChangeEnd) {
    final owed = _started;
    final values = _sent ?? _values;
    _active = null;
    _tie = false;
    _started = false;
    _sent = null;
    if (owed && onChangeEnd != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onChangeEnd(values));
    }
  }

  double get _width => context.size?.width ?? 0;

  double _lower(int thumb, List<double> values) =>
      thumb == 1 ? values[0] : widget.scale.min;

  double _upper(int thumb, List<double> values) =>
      thumb == 0 && values.length == 2
      ? values[1]
      : widget.scale.clamp(widget.scale.max);

  /// The value under [dx], unsnapped.
  double _rawValueAt(double dx) {
    final scale = widget.scale;
    return scale.min + _fractionAt(dx) * scale.span;
  }

  double _fractionAt(double dx) {
    final track = _width - 2 * _inset;
    if (track <= 0) return 0;
    final fraction = ((dx - _inset) / track).clamp(0.0, 1.0);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return rtl ? 1 - fraction : fraction;
  }

  /// The thumb nearest to [value]; null while two equal thumbs tie.
  int? _nearest(double value) {
    final values = _values;
    if (values.length == 1) return 0;
    final toStart = (value - values[0]).abs();
    final toEnd = (value - values[1]).abs();
    if (toStart < toEnd) return 0;
    if (toEnd < toStart) return 1;
    if (value < values[0]) return 0;
    if (value > values[1]) return 1;
    return null;
  }

  List<double> _with(int thumb, double value, List<double> values) {
    final next = List.of(values);
    next[thumb] = value.clamp(_lower(thumb, values), _upper(thumb, values));
    return next;
  }

  void _moveTo(double dx) {
    final active = _active;
    if (active == null) return;
    final values = _values;
    final next = _with(active, widget.scale.valueAt(_fractionAt(dx)), values);
    if (listEquals(next, values)) return;
    _sent = next;
    widget.onChanged?.call(next);
  }

  void _start() {
    _started = true;
    widget.onChangeStart?.call(_values);
  }

  void _onTapDown(TapDownDetails details) {
    if (!_adjustable) return;
    final value = _rawValueAt(details.localPosition.dx);
    final values = _values;
    // A tap on two equal thumbs moves the one that can go there (pinned
    // at a limit: deferred, the other one cannot move).
    final thumb = _nearest(value) ?? (values.last >= widget.scale.max ? 0 : 1);
    setState(() => _active = thumb);
  }

  void _onTapUp(TapUpDetails details) {
    if (!_adjustable || _active == null) return;
    _start();
    _moveTo(details.localPosition.dx);
    _end();
  }

  void _onDragStart(DragStartDetails details) {
    if (!_adjustable) return;
    final thumb = _nearest(_rawValueAt(details.localPosition.dx));
    setState(() {
      _active = thumb;
      _tie = thumb == null;
    });
    _start();
    if (thumb != null) _moveTo(details.localPosition.dx);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_adjustable || !_started) return;
    if (_tie) {
      final values = _values;
      final value = _rawValueAt(details.localPosition.dx);
      if (value == values[0]) return;
      setState(() {
        _active = value < values[0] ? 0 : 1;
        _tie = false;
      });
    }
    _moveTo(details.localPosition.dx);
  }

  void _end() {
    final owed = _started;
    final values = _sent ?? _values;
    setState(() {
      _active = null;
      _tie = false;
      _started = false;
      _sent = null;
    });
    if (owed) widget.onChangeEnd?.call(values);
  }

  void _cancelTap() {
    // A drag took over, or the pointer left: keep the drag's state.
    if (!_started && _active != null) setState(() => _active = null);
  }

  /// Keyboard and semantic actions: sets [thumb] to [value] within its
  /// bounds.
  void _adjust(int thumb, double value) {
    if (!_adjustable) return;
    final values = _values;
    final next = _with(thumb, value, values);
    if (listEquals(next, values)) return;
    widget.onChangeStart?.call(values);
    widget.onChanged?.call(next);
    widget.onChangeEnd?.call(next);
  }

  /// The value [steps] grid steps from [thumb]'s value.
  double _stepped(int thumb, int steps) =>
      widget.scale.stepFrom(_values[thumb], steps);

  Map<ShortcutActivator, VoidCallback> _keys(int thumb) {
    if (!_adjustable) return const {};
    final scale = widget.scale;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = rtl ? -1 : 1;
    final page = scale.pageStepCount;
    final values = _values;
    return {
      const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
          _adjust(thumb, _stepped(thumb, forward)),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
          _adjust(thumb, _stepped(thumb, -forward)),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
          _adjust(thumb, _stepped(thumb, 1)),
      const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
          _adjust(thumb, _stepped(thumb, -1)),
      const SingleActivator(LogicalKeyboardKey.pageUp): () =>
          _adjust(thumb, _stepped(thumb, page)),
      const SingleActivator(LogicalKeyboardKey.pageDown): () =>
          _adjust(thumb, _stepped(thumb, -page)),
      const SingleActivator(LogicalKeyboardKey.home): () =>
          _adjust(thumb, _lower(thumb, values)),
      const SingleActivator(LogicalKeyboardKey.end): () =>
          _adjust(thumb, _upper(thumb, values)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final preview = widget.look == DsSliderLook.preview;
    final values = _values;
    final scale = widget.scale;
    final labels = widget.thumbLabels;
    final format = widget.formatValue;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget track = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _cancelTap,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: (_) => _end(),
      onHorizontalDragCancel: _end,
      child: CustomMultiChildLayout(
        delegate: _TrackLayout(
          fractions: [for (final v in values) scale.fractionOf(v)],
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
        children: [
          LayoutId(
            id: _TrackPart.track,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: preview
                    ? scheme.outlineVariant
                    : scheme.surfaceContainerHighest,
                shape: preview
                    ? const StadiumBorder()
                    : const RoundedRectangleBorder(),
              ),
            ),
          ),
          LayoutId(
            id: _TrackPart.selected,
            child: ColoredBox(color: scheme.primary),
          ),
          for (var thumb = 0; thumb < values.length; thumb++)
            LayoutId(
              id: thumb,
              child: _Thumb(
                look: widget.look,
                pressed: _active == thumb,
                focused: _focused[thumb],
                duration: reduceMotion
                    ? DsMotion.durationReduced
                    : DsMotion.durationPressed,
                semantics: labels == null || format == null
                    ? null
                    : _ThumbSemantics(
                        label: labels[thumb],
                        value: format(values[thumb]),
                        hint: widget.hint,
                        increased: _semanticTarget(thumb, 1),
                        decreased: _semanticTarget(thumb, -1),
                        format: format,
                      ),
                availability: widget.availability,
                keys: _keys(thumb),
                focusNode: thumb == 0 ? widget.focusNode : null,
                autofocus: thumb == 0 && widget.autofocus,
                onFocusHighlight: (value) {
                  if (_focused[thumb] != value) {
                    setState(() => _focused[thumb] = value);
                  }
                },
                onAdjust: (value) => _adjust(thumb, value),
              ),
            ),
        ],
      ),
    );

    if (_adjustable) {
      track = MouseRegion(cursor: SystemMouseCursors.click, child: track);
    }
    return labels == null ? ExcludeSemantics(child: track) : track;
  }

  /// The value a semantic increase ([direction] 1) or decrease (-1) sets,
  /// or null at the bound.
  double? _semanticTarget(int thumb, int direction) {
    if (!_adjustable) return null;
    final values = _values;
    final target = _stepped(
      thumb,
      direction,
    ).clamp(_lower(thumb, values), _upper(thumb, values));
    return target == values[thumb] ? null : target;
  }
}

/// The non-thumb children of the track layout (thumbs use their index).
enum _TrackPart { track, selected }

/// Lays out the track, the selected range and the 48 × 48 thumb targets:
/// fills the width (320 without a bound) and is 48 high, so intrinsic
/// sizing works.
class _TrackLayout extends MultiChildLayoutDelegate {
  _TrackLayout({required this.fractions, required this.rtl});

  final List<double> fractions;
  final bool rtl;

  static const double _target = DsSize.touchTargetMobile;

  @override
  Size getSize(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.hasBoundedWidth
          ? constraints.maxWidth
          : DsSize.fieldDefaultWidth,
      _target,
    ),
  );

  @override
  void performLayout(Size size) {
    const inset = _target / 2;
    final length = size.width - 2 * inset > 0 ? size.width - 2 * inset : 0.0;
    double xOf(double fraction) =>
        inset + (rtl ? 1 - fraction : fraction) * length;
    final top = (size.height - DsSize.sliderTrack) / 2;
    const bar = BoxConstraints.tightFor(height: DsSize.sliderTrack);

    layoutChild(
      _TrackPart.track,
      bar.copyWith(minWidth: length, maxWidth: length),
    );
    positionChild(_TrackPart.track, Offset(inset, top));

    final from = fractions.length == 1 ? xOf(0) : xOf(fractions[0]);
    final to = xOf(fractions.last);
    final start = from < to ? from : to;
    final width = (to - from).abs();
    layoutChild(
      _TrackPart.selected,
      bar.copyWith(minWidth: width, maxWidth: width),
    );
    positionChild(_TrackPart.selected, Offset(start, top));

    for (var thumb = 0; thumb < fractions.length; thumb++) {
      layoutChild(thumb, BoxConstraints.tight(const Size.square(_target)));
      positionChild(
        thumb,
        Offset(xOf(fractions[thumb]) - inset, (size.height - _target) / 2),
      );
    }
  }

  @override
  bool shouldRelayout(_TrackLayout oldDelegate) =>
      !listEquals(fractions, oldDelegate.fractions) || rtl != oldDelegate.rtl;
}

/// What a screen reader hears for one thumb.
@immutable
class _ThumbSemantics {
  const _ThumbSemantics({
    required this.label,
    required this.value,
    required this.hint,
    required this.increased,
    required this.decreased,
    required this.format,
  });

  final String label;
  final String value;
  final String? hint;

  /// Values a semantic increase / decrease sets; null at the bound.
  final double? increased;
  final double? decreased;
  final String Function(double value) format;
}

/// One thumb in its 48 × 48 target: the focus stop, the adjustable
/// semantics node and the circle (24, 28 while pressed).
class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.look,
    required this.pressed,
    required this.focused,
    required this.duration,
    required this.semantics,
    required this.availability,
    required this.keys,
    required this.focusNode,
    required this.autofocus,
    required this.onFocusHighlight,
    required this.onAdjust,
  });

  final DsSliderLook look;
  final bool pressed;
  final bool focused;
  final Duration duration;
  final _ThumbSemantics? semantics;
  final DsFieldAvailability availability;
  final Map<ShortcutActivator, VoidCallback> keys;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<bool> onFocusHighlight;

  /// Sets the thumb to a value (semantic increase / decrease).
  final ValueChanged<double> onAdjust;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final diameter = pressed ? DsSize.sliderThumbPressed : DsSize.sliderThumb;
    final BorderSide side;
    if (look == DsSliderLook.preview) {
      side = BorderSide(
        color: scheme.surface,
        width: DsSize.sliderPreviewThumbStroke,
      );
    } else if (focused) {
      side = context.dsElevations.focusIndicator.copyWith(
        color: scheme.outline,
      );
    } else {
      side = BorderSide.none;
    }

    final circle = Center(
      child: AnimatedContainer(
        duration: duration,
        curve: DsMotion.easingStandard,
        width: diameter,
        height: diameter,
        decoration: ShapeDecoration(
          color: scheme.primary,
          shape: CircleBorder(side: side),
        ),
      ),
    );

    final semantics = this.semantics;
    if (semantics == null) return circle;

    final increased = semantics.increased;
    final decreased = semantics.decreased;

    return Semantics(
      container: true,
      slider: true,
      label: semantics.label,
      value: semantics.value,
      hint: semantics.hint,
      enabled: !availability.isDisabled,
      readOnly: availability.isReadOnly,
      increasedValue: increased == null ? null : semantics.format(increased),
      decreasedValue: decreased == null ? null : semantics.format(decreased),
      onIncrease: increased == null ? null : () => onAdjust(increased),
      onDecrease: decreased == null ? null : () => onAdjust(decreased),
      child: CallbackShortcuts(
        bindings: keys,
        child: FocusableActionDetector(
          enabled: !availability.isDisabled,
          focusNode: focusNode,
          autofocus: autofocus,
          onShowFocusHighlight: onFocusHighlight,
          child: circle,
        ),
      ),
    );
  }
}
