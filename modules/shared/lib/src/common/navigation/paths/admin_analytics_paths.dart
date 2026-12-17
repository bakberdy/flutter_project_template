/// Pages of the metrics section that other admin modules open (BRQ-13 A13).
/// Absolute paths below `/home`; the `...Segment` constants are the same
/// pages relative to the section, for its router.
abstract final class AdminAnalyticsPaths {
  /// The counter of users from Kazakhstan, opened from a staff alert.
  static const String userCountsSegment = 'users';
  static const String userCounts = '/home/metrics/$userCountsSegment';
}
