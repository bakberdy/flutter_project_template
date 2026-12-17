import 'package:flutter/foundation.dart';

/// The value of a `Shared/RangeField`: a lower and an upper whole-number
/// limit, each null while its input is empty (no limit on that side).
///
/// It may be invalid (`start > end`, or outside the field's domain): the
/// field keeps and shows what was typed; [isValidWithin] tells a form
/// whether it can be submitted, with the same rules the field shows.
@immutable
class DsNumberRange {
  const DsNumberRange({this.start, this.end});

  final int? start;
  final int? end;

  /// What is wrong within [min]…[max]: a limit outside the domain, or a
  /// [start] above [end] (only when both are set). Empty limits are fine.
  ({bool startOutside, bool endOutside, bool reversed}) checkWithin(
    int min,
    int max,
  ) {
    final start = this.start;
    final end = this.end;
    bool outside(int? value) => value != null && (value < min || value > max);
    return (
      startOutside: outside(start),
      endOutside: outside(end),
      reversed: start != null && end != null && start > end,
    );
  }

  /// Whether both limits lie within [min]…[max] and `start ≤ end`; empty
  /// limits are valid.
  bool isValidWithin(int min, int max) {
    final check = checkWithin(min, max);
    return !check.startOutside && !check.endOutside && !check.reversed;
  }

  @override
  bool operator ==(Object other) =>
      other is DsNumberRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'DsNumberRange($start, $end)';
}
