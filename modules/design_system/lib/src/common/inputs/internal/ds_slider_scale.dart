import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// The value scale of a slider: [min]…[max], continuous or with
/// [divisions] equal steps.
///
/// Every method is safe in release builds (asserts stripped): a [max]
/// below [min] is read as [min], values outside are clamped.
@immutable
class DsSliderScale {
  const DsSliderScale({
    required this.min,
    required this.max,
    this.divisions,
  }) : assert(min < max, 'min must be below max'),
       assert(
         divisions == null || divisions > 0,
         'divisions must be positive',
       );

  final double min;
  final double max;
  final int? divisions;

  /// Steps of a continuous slider for the arrow keys and the semantic
  /// increase / decrease actions.
  static const int continuousSteps = 100;

  /// Arrow-key steps in one Page Up / Page Down.
  static const int pageSteps = 10;

  /// [max], never below [min].
  double get _max => max < min ? min : max;

  double get span => _max - min;

  /// Number of grid steps: the divisions, or [continuousSteps].
  int get _count {
    final divisions = this.divisions;
    return divisions == null || divisions < 1 ? continuousSteps : divisions;
  }

  /// One arrow-key step: one division, or a hundredth of the range.
  double get step => span / _count;

  /// Steps in one Page Up / Page Down: ten, at most the whole grid.
  int get pageStepCount => math.min(pageSteps, _count);

  /// Page Up / Page Down distance: ten steps, at most the whole range.
  double get pageStep => step * pageStepCount;

  /// [value] within [min]…[max].
  double clamp(double value) => value.clamp(min, _max);

  /// [value] clamped to the scale and, with divisions, snapped to the
  /// nearest one.
  double snap(double value) {
    final clamped = clamp(value);
    if (divisions == null || span == 0) return clamped;
    return _at(((clamped - min) / span * _count).round());
  }

  /// The grid point [index] (exactly [max] at the last one).
  double _at(int index) {
    if (index <= 0) return min;
    if (index >= _count) return _max;
    return min + index * span / _count;
  }

  /// [value] moved by [steps] grid steps: snapped to the grid first, so an
  /// off-grid value moves to a neighbouring grid point, never two; the
  /// result is a grid point within the scale.
  double stepFrom(double value, int steps) {
    if (span == 0) return min;
    final exact = (clamp(value) - min) / span * _count;
    final rounded = exact.round();
    final index = (exact - rounded).abs() < 1e-9 || steps == 0
        ? rounded + steps
        : (steps > 0 ? exact.floor() + steps : exact.ceil() + steps);
    return _at(index);
  }

  /// Where [value] sits on the track, from 0 (at [min]) to 1.
  double fractionOf(double value) =>
      span == 0 ? 0 : (clamp(value) - min) / span;

  /// The snapped value at [fraction] of the track.
  double valueAt(double fraction) => snap(min + fraction.clamp(0, 1) * span);
}
