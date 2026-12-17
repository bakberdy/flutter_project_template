import 'package:flutter/foundation.dart';

/// One option of a filter group (for example «Алматы», «Бег», «Сегодня» or
/// «Заблокированные»): an [id] the screen maps back to its filter value and
/// the [label] it shows.
@immutable
class FilterOption {
  const FilterOption({
    required this.id,
    required this.label,
    this.semanticLabel,
  }) : assert(label != '', 'A filter option needs a label');

  final String id;
  final String label;

  /// What a screen reader says instead of [label], for a short code such
  /// as `S1`; null reads [label].
  final String? semanticLabel;

  @override
  bool operator ==(Object other) =>
      other is FilterOption &&
      other.id == id &&
      other.label == label &&
      other.semanticLabel == semanticLabel;

  @override
  int get hashCode => Object.hash(id, label, semanticLabel);
}
