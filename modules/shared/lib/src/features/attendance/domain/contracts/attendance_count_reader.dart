import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// The Organizer's attendance counters of an event, for the event page and
/// My events (BRQ-06 S2 step 2, S4, R6, R8, R11, AC14, AC15): [marked] of
/// [total], the Organizer included in both, never a percent.
class AttendanceCount extends Equatable {
  const AttendanceCount({
    required this.marked,
    required this.total,
    required this.isClosed,
    required this.isNotRecorded,
  });

  final int marked;
  final int total;

  /// True from end + 24 h: «Пришли N из M»; before it «Отмечено N из M».
  final bool isClosed;

  /// True when the event ended without a participant record: «Явка не
  /// отмечена».
  final bool isNotRecorded;

  @override
  List<Object?> get props => [marked, total, isClosed, isNotRecorded];
}

/// Reads the counters of an event the signed-in user organizes. The
/// attendance module implements it (`attendances_get_summary`); other modules
/// use it without importing that module.
abstract interface class AttendanceCountReader {
  FutureEither<AttendanceCount> read(String eventId);
}
