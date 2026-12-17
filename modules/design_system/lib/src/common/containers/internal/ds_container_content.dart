import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The auto-layout of `Shared/Container`: a column with padding 16 and gap
/// 12 holding `Title` (`title/medium`), `Body` (`body/medium`, both `On
/// Surface`) and the text `Action`. Each part is left out when absent.
class DsContainerContent extends StatelessWidget {
  const DsContainerContent({
    this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.titleIsHeader = true,
    super.key,
  });

  final String? title;
  final Widget? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Announces the title as a heading; false inside a card, which reads as
  /// one button.
  final bool titleIsHeader;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final title = this.title;
    final body = this.body;
    final actionLabel = this.actionLabel;

    return Padding(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing12,
        children: [
          if (title != null)
            Semantics(
              header: titleIsHeader,
              child: Text(
                title,
                style: text.titleMedium?.copyWith(color: scheme.onSurface),
              ),
            ),
          if (body != null)
            DefaultTextStyle.merge(
              style: text.bodyMedium?.copyWith(color: scheme.onSurface),
              child: body,
            ),
          if (actionLabel != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DsButton(
                label: actionLabel,
                onPressed: onAction,
                type: DsButtonType.text,
                expand: false,
              ),
            ),
        ],
      ),
    );
  }
}
