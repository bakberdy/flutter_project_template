/// Which page numbers `Desktop/Pagination` shows: the first two, the last
/// two and the current page, with null for a gap ("…"). A gap of a single
/// page shows that page instead.
///
/// Figma: First (page 1 of 12) is 1 2 … 11 12; Middle (6 of 12) is
/// 1 2 … 6 … 11 12.
abstract final class DsPageWindow {
  static List<int?> of(int index, int count) {
    final pages = <int>{0, 1, count - 2, count - 1, index}
      ..removeWhere((page) => page < 0 || page >= count);
    final sorted = pages.toList()..sort();
    final window = <int?>[];
    for (final page in sorted) {
      final previous = window.isEmpty ? null : window.last;
      if (previous != null) {
        if (page - previous == 2) {
          window.add(previous + 1);
        } else if (page - previous > 2) {
          window.add(null);
        }
      }
      window.add(page);
    }
    return window;
  }
}
