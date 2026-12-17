import 'package:flutter_test/flutter_test.dart';

/// One row of an expectation matrix: [what] is in the widget tree exactly
/// for the values in [when] (viewers, object statuses, or pairs of both), as
/// the requirement [brq] says.
///
/// A test keeps its matrix as a list of these and walks it with
/// [expectShownWhen], so one glance shows the rule and where it comes from.
class ShownWhen<T> {
  const ShownWhen(
    this.what, {
    required this.brq,
    required this.when,
    required this.finder,
  });

  /// What the row is about, in words ("Join button").
  final String what;

  /// The requirement the row pins ("BRQ-05 S2, AC-3").
  final String brq;

  /// The values for which [what] must be present; absent for all others.
  final Set<T> when;

  /// Finds [what] on the pumped screen.
  final Finder Function() finder;
}

/// Checks every row of [rules] for [value]: present when the row lists it,
/// absent from the widget tree (not merely disabled) otherwise.
void expectShownWhen<T>(Iterable<ShownWhen<T>> rules, T value) {
  for (final rule in rules) {
    final shown = rule.when.contains(value);
    expect(
      rule.finder(),
      shown ? findsWidgets : findsNothing,
      reason:
          '${rule.what} must be ${shown ? 'shown' : 'absent'} for $value '
          '(${rule.brq})',
    );
  }
}
