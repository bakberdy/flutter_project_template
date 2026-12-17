import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:flutter/foundation.dart';

/// One row of `Shared/SearchQuickResults` (Figma `Result N` and
/// `Result N Meta`), supplied by the caller.
@immutable
class DsSearchResult {
  const DsSearchResult({
    required this.text,
    this.icon = DsIcons.search,
    this.meta,
    this.value,
  });

  /// Figma `Result N`: one line, ellipsized when too long.
  final String text;

  /// The leading icon of a suggestion. Recent rows always show
  /// `Shared/Icon/Clock`.
  final DsIcons icon;

  /// Figma `Result N Meta`: the type label at the end of a suggestion, for
  /// example "Places". Not shown on recent rows.
  final String? meta;

  /// The caller's own payload for this row, for example the id of the
  /// meetup or place it stands for, so that rows with the same [text] stay
  /// distinct. Not shown. Part of equality, so it should have value
  /// equality itself.
  final Object? value;

  @override
  bool operator ==(Object other) =>
      other is DsSearchResult &&
      other.text == text &&
      other.icon == icon &&
      other.meta == meta &&
      other.value == value;

  @override
  int get hashCode => Object.hash(text, icon, meta, value);
}
