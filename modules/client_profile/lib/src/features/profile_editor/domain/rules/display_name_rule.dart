/// Display name length: 2–40 characters after trimming,
/// counted as the data source counts them (Unicode code points).
abstract final class DisplayNameRule {
  static const minLength = 2;
  static const maxLength = 40;

  /// The length the data source checks of [trimmed].
  static int lengthOf(String trimmed) => trimmed.runes.length;
}
