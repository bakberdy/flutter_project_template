import 'package:design_system/src/common/inputs/internal/ds_field_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame `Supporting`: the helper, error or success message, which
/// wraps, and the optional counter at the end, 8 apart.
///
/// The helper and success messages are excluded from semantics (the input
/// reads them as its hint); an error is a live region; the counter is its
/// own node.
class DsFieldSupporting extends StatelessWidget {
  const DsFieldSupporting({
    required this.message,
    required this.kind,
    required this.disabled,
    this.counter,
    this.counterColor,
    super.key,
  });

  final String? message;
  final DsSupportingKind kind;
  final bool disabled;
  final String? counter;

  /// Color of the counter; the message color when null.
  final Color? counterColor;

  @override
  Widget build(BuildContext context) {
    final color = DsFieldStyle.supporting(
      context.dsColors,
      kind: kind,
      disabled: disabled,
    );
    final style = context.dsText.bodySmall;
    final message = this.message;
    final counter = this.counter;

    final messageText = message == null
        ? null
        : Text(message, style: style?.copyWith(color: color));

    return Row(
      spacing: DsSpacing.spacing8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: switch (messageText) {
            null => const SizedBox.shrink(),
            // An error is announced when it appears, even while focus is
            // elsewhere; the input also reads it as its hint.
            final text when kind == DsSupportingKind.error => Semantics(
              container: true,
              liveRegion: true,
              child: text,
            ),
            final text => ExcludeSemantics(child: text),
          },
        ),
        if (counter != null)
          // Its own node, so screen readers can reach the count.
          Semantics(
            container: true,
            child: Text(
              counter,
              style: style?.copyWith(
                color: disabled ? color : (counterColor ?? color),
              ),
            ),
          ),
      ],
    );
  }
}
