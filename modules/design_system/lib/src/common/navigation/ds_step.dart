import 'package:flutter/foundation.dart';

/// One step of a `Shared/Stepper` (Figma `Step 1` … `Step 5`).
@immutable
class DsStep {
  const DsStep({required this.title})
    : assert(title != '', 'A step needs a title');

  /// Figma `Step N` text.
  final String title;
}
