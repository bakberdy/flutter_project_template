import 'package:material_ui/material_ui.dart';

/// A `RawDialogRoute` that closes with its own [exitDuration]
/// (`motion/duration/exit`), which `showGeneralDialog` cannot set.
/// Used by the image viewer.
class DsGeneralRoute<T> extends RawDialogRoute<T> {
  DsGeneralRoute({
    required super.pageBuilder,
    required this.exitDuration,
    super.barrierDismissible,
    super.barrierColor,
    super.barrierLabel,
    super.transitionDuration,
    super.transitionBuilder,
  });

  /// Duration of the closing transition.
  final Duration exitDuration;

  @override
  Duration get reverseTransitionDuration => exitDuration;
}
