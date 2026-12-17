import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/FormGroup`: a titled group of form fields.
///
/// [title] in `title/medium` and the optional [description] in `body/small`
/// head the group; a group-level [errorText] (`Validation=Error`) follows
/// under them, then [children] 16 apart. The group fills its parent's width
/// and hugs its height. Disabled dims the group to the disabled opacity and
/// blocks input and focus.
class DsFormGroup extends StatelessWidget {
  const DsFormGroup({
    required this.title,
    required this.children,
    this.description,
    this.errorText,
    this.enabled = true,
    super.key,
  }) : assert(title != '', 'A form group needs a title');

  /// Figma `Title`.
  final String title;

  /// Figma `Description`.
  final String? description;

  /// Figma `Content`: the fields of the group.
  final List<Widget> children;

  /// Figma `Error Message`; non-null is `Validation=Error`.
  final String? errorText;

  /// Figma `Availability`: false is Disabled.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final description = this.description;
    final errorText = this.errorText;

    final group = Semantics(
      container: true,
      explicitChildNodes: true,
      // Disabled is announced on the group node.
      enabled: enabled ? null : false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing8,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.titleMedium?.copyWith(color: scheme.onSurface),
            ),
          ),
          if (description != null)
            Text(
              description,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          if (errorText != null)
            Semantics(
              liveRegion: true,
              child: Text(
                errorText,
                style: text.bodySmall?.copyWith(color: scheme.error),
              ),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing16,
            children: children,
          ),
        ],
      ),
    );

    if (enabled) return group;
    return Opacity(
      opacity: DsState.disabledContent,
      child: ExcludeFocus(child: IgnorePointer(child: group)),
    );
  }
}
