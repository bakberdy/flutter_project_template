import 'package:equatable/equatable.dart';

/// A planned maintenance window (BRQ-01 S9 step 5, R19), in UTC.
final class MaintenanceWindow extends Equatable {
  const MaintenanceWindow({required this.startsAt, required this.endsAt});

  /// The banner shows from this long before the window starts (R19).
  static const noticePeriod = Duration(hours: 24);

  final DateTime startsAt;
  final DateTime endsAt;

  /// The window has started and not ended.
  bool isActive(DateTime now) =>
      !now.isBefore(startsAt) && now.isBefore(endsAt);

  /// The window has ended.
  bool hasEnded(DateTime now) => !now.isBefore(endsAt);

  /// The banner is due: the window starts within [noticePeriod], or runs.
  bool isNoticeDue(DateTime now) =>
      !hasEnded(now) && !now.isBefore(startsAt.subtract(noticePeriod));

  /// Dismissal key of the banner: a changed window shows again.
  String get key => startsAt.toUtc().toIso8601String();

  @override
  List<Object?> get props => [startsAt, endsAt];
}
