import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The width class of a window, with the Material 3 breakpoints: a phone in
/// portrait is [compact], a phone in landscape or a small tablet is
/// [medium], a tablet in landscape or a large tablet is [expanded].
enum DsWindowWidth {
  /// Narrower than `DsWindowSize.mediumMinWidth` (600).
  compact,

  /// From 600 to just under `DsWindowSize.expandedMinWidth` (840).
  medium,

  /// 840 and wider.
  expanded,
}

/// The size class of the window a screen lays out in: its [width] class and
/// whether it is [short] (a phone in landscape).
///
/// Read it with `context.dsWindowSize`. Screens pick their layout from it
/// instead of comparing pixel widths: the main navigation is a bottom bar in
/// a compact, tall window and a rail otherwise ([usesNavigationRail]).
@immutable
class DsWindowSize {
  const DsWindowSize({required this.width, required this.short});

  /// The size class of a window of [size] logical pixels.
  factory DsWindowSize.of(Size size) => DsWindowSize(
    width: size.width >= expandedMinWidth
        ? DsWindowWidth.expanded
        : size.width >= mediumMinWidth
        ? DsWindowWidth.medium
        : DsWindowWidth.compact,
    short: size.height < shortMaxHeight,
  );

  /// Smallest width of a [DsWindowWidth.medium] window.
  static const double mediumMinWidth = 600;

  /// Smallest width of a [DsWindowWidth.expanded] window.
  static const double expandedMinWidth = 840;

  /// A window lower than this is [short]: a phone in landscape.
  static const double shortMaxHeight = 480;

  final DsWindowWidth width;

  /// Whether the window is lower than [shortMaxHeight].
  final bool short;

  bool get isCompact => width == DsWindowWidth.compact;

  /// Whether the main navigation is a rail at the side rather than a bar at
  /// the bottom: in every window wider than compact, and in a short one,
  /// where a bottom bar would take too much of the height.
  bool get usesNavigationRail => !isCompact || short;

  @override
  bool operator ==(Object other) =>
      other is DsWindowSize && other.width == width && other.short == short;

  @override
  int get hashCode => Object.hash(width, short);

  @override
  String toString() => 'DsWindowSize(${width.name}${short ? ', short' : ''})';
}
