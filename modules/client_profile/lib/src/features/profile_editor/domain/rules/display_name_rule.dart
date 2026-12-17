/// Display name length (BRQ-01 R11): 2–40 characters after trimming,
/// counted as the backend counts them (Unicode code points).
abstract final class DisplayNameRule {
  static const minLength = 2;
  static const maxLength = 40;

  /// The length the backend checks of [trimmed].
  static int lengthOf(String trimmed) => trimmed.runes.length;
}
