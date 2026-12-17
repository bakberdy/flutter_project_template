import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Header` / `Footer`: `body/small` in `On Surface Variant`, 16 from the
/// sides; the header is announced as a heading.
class DsListGroupNote extends StatelessWidget {
  const DsListGroupNote({
    required this.text,
    required this.header,
    super.key,
  });

  final String text;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final note = Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpacing.spacing16),
      child: Text(
        text,
        style: context.dsText.bodySmall?.copyWith(
          color: context.dsColors.onSurfaceVariant,
        ),
      ),
    );
    return header ? Semantics(header: true, child: note) : note;
  }
}
