import 'package:equatable/equatable.dart';

/// The time left until a moment, for example until a new code may be
/// requested.
class Countdown extends Equatable {
  const Countdown(this.remaining);

  /// The time left until [until] at [now].
  factory Countdown.until(DateTime until, {required DateTime now}) {
    final remaining = until.difference(now);
    return Countdown(remaining.isNegative ? Duration.zero : remaining);
  }

  /// Never negative.
  final Duration remaining;

  /// Whether the moment has come.
  bool get isOver => remaining <= Duration.zero;

  @override
  List<Object?> get props => [remaining];
}
