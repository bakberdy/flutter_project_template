import 'package:flutter/foundation.dart';

/// A button of an overlay's `Actions` (Figma `Primary action`,
/// `Secondary action`): its label and what a tap does.
///
/// A tap runs [onPressed] and then, when [closes], closes the overlay with
/// [value] as its result. [destructive] draws the primary button in
/// `Tone=Destructive` (irreversible actions). [enabled] false and
/// [loading] keep the overlay open and ignore taps; [loading] shows the
/// button spinner.
@immutable
class DsOverlayAction<T> {
  const DsOverlayAction({
    required this.label,
    this.value,
    this.onPressed,
    this.destructive = false,
    this.closes = true,
    this.enabled = true,
    this.loading = false,
  }) : assert(label != '', 'An overlay action needs a label');

  /// Figma `Label` of the button.
  final String label;

  /// Result of the overlay when this action closes it.
  final T? value;

  /// Runs before the overlay closes.
  final VoidCallback? onPressed;

  final bool destructive;

  /// False keeps the overlay open (for example while a code is verified).
  final bool closes;

  final bool enabled;
  final bool loading;
}
