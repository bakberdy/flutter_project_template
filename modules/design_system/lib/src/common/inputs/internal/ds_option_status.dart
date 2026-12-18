import 'package:design_system/src/common/actions/internal/ds_action_spinner.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// What a selection list says instead of rows.
enum DsOptionStatusKind { loading, empty, error }

/// Figma frame `Result` of `Shared/Combobox` (`Menu=Loading`,
/// `No Results`, `Error`): padding 16, gap 12; the spinner in a 24 box
/// while loading; the text in `body/medium`, `On Surface Variant`
/// (`Error` for an error). A live region, so the change is announced.
class DsOptionStatus extends StatelessWidget {
  const DsOptionStatus({required this.kind, required this.text, super.key});

  final DsOptionStatusKind kind;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final color = kind == DsOptionStatusKind.error
        ? scheme.error
        : scheme.onSurfaceVariant;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.spacing16),
        child: Row(
          spacing: DsSpacing.spacing12,
          children: [
            if (kind == DsOptionStatusKind.loading)
              SizedBox.square(
                dimension: DsSize.icon,
                child: Center(
                  child: DsActionSpinner(color: scheme.onSurface),
                ),
              ),
            Expanded(
              child: Text(
                text,
                style: context.dsText.bodyMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
