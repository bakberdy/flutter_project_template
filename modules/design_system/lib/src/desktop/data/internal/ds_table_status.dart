import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/desktop/data/ds_table_message.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The Empty / Error status of `Desktop/Table` under the header row: a
/// centred column (padding 24, gap 8) of the `Status/Empty` or
/// `Status/Error` icon, the heading (`title/medium` `On Surface`), the
/// optional description (`body/medium` `On Surface`) and, with an action label, a
/// `Shared/Button/Secondary` Medium. Texts wrap. The block is a live
/// region so the new state is announced.
class DsTableStatus extends StatelessWidget {
  const DsTableStatus({
    required this.message,
    required this.error,
    super.key,
  });

  final DsTableMessage message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final actionLabel = message.actionLabel;
    final description = message.description;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: DsSpacing.spacing8,
          children: [
            DsIcon(
              error ? DsIcons.statusError : DsIcons.statusEmpty,
              color: error ? scheme.error : scheme.onSurfaceVariant,
            ),
            Semantics(
              header: true,
              child: Text(
                message.title,
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(color: scheme.onSurface),
              ),
            ),
            if (description != null)
              Text(
                description,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: scheme.onSurface),
              ),
            if (actionLabel != null)
              DsButton(
                label: actionLabel,
                type: DsButtonType.secondary,
                expand: false,
                onPressed: message.onAction,
              ),
          ],
        ),
      ),
    );
  }
}
