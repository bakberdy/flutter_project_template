import 'package:design_system/src/common/inputs/internal/ds_field_root.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// The layout of `Shared/Slider` and `Shared/RangeSlider`: label, value
/// text, track and helper, 8 apart; the whole at 38 % when disabled. The
/// texts are excluded from semantics: the thumbs carry them.
class DsSliderFrame extends StatelessWidget {
  const DsSliderFrame({
    required this.label,
    required this.valueText,
    required this.helperText,
    required this.disabled,
    required this.track,
    super.key,
  });

  final String label;
  final String valueText;
  final String? helperText;
  final bool disabled;
  final Widget track;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final helper = helperText;

    final content = DsFieldRoot(
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        ExcludeSemantics(
          child: Text(
            valueText,
            style: text.bodyMedium?.copyWith(color: scheme.onSurface),
          ),
        ),
        track,
        if (helper != null)
          ExcludeSemantics(
            child: Text(
              helper,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
    // Always the same tree, so the track keeps its state when disabled.
    return Opacity(
      opacity: disabled ? DsState.disabledContent : DsState.opaque,
      child: content,
    );
  }
}
