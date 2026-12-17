import 'package:design_system/src/common/overlays/internal/ds_overlay_close_button.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// The `Header` row of an overlay: the title (a heading that wraps) and an
/// optional close button, centred on the cross axis. An empty title
/// keeps only the close button at the end.
class DsOverlayHeader extends StatelessWidget {
  const DsOverlayHeader({
    required this.title,
    required this.style,
    required this.gap,
    this.onClose,
    super.key,
  });

  final String title;
  final TextStyle? style;
  final double gap;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final onClose = this.onClose;
    return ConstrainedBox(
      // The header keeps the close button's height without one.
      constraints: const BoxConstraints(minHeight: DsSize.touchTargetMobile),
      child: Row(
        spacing: gap,
        children: [
          if (title.isEmpty)
            const Spacer()
          else
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: style),
              ),
            ),
          if (onClose != null) DsOverlayCloseButton(onPressed: onClose),
        ],
      ),
    );
  }
}
