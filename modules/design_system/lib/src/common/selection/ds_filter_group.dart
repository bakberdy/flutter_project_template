import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/FilterGroup`: one repeatable group of a filter panel — a
/// [title], an optional [helper] and the [content] slot (for example a list
/// of checkboxes, radios or a range), in a column with 12 gaps. Content
/// fills the width.
class DsFilterGroup extends StatelessWidget {
  const DsFilterGroup({
    required this.title,
    required this.content,
    this.helper,
    super.key,
  }) : assert(title != '', 'A filter group needs a title');

  /// Figma `Title`, `title/medium` in `On Surface`.
  final String title;

  /// Figma `Helper`, `body/small` in `On Surface Variant`; null is
  /// `Show helper=false`.
  final String? helper;

  /// Figma `Content`.
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final helper = this.helper;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: DsSpacing.spacing12),
          Text(
            helper,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: DsSpacing.spacing12),
        content,
      ],
    );
  }
}
