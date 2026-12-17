import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The two Medium actions of a product panel or picker: the
/// `Button/Outlined` [secondaryLabel] and the `Button/Primary`
/// [primaryLabel] — [stacked] one over the other over the full width (gap
/// [gap], the primary one first, like every sheet) or side by side in equal
/// halves (gap 12). With [divided] a 1 dp `Outline Variant` line runs on top,
/// 16 above the buttons. A null callback disables its button.
class PanelActions extends StatelessWidget {
  const PanelActions({
    required this.secondaryLabel,
    required this.onSecondary,
    required this.primaryLabel,
    required this.onPrimary,
    required this.stacked,
    this.gap = DsSpacing.spacing8,
    this.divided = false,
    super.key,
  });

  final String secondaryLabel;
  final VoidCallback? onSecondary;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool stacked;

  /// Gap of the stacked buttons.
  final double gap;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final secondary = DsButton(
      label: secondaryLabel,
      type: DsButtonType.outlined,
      onPressed: onSecondary,
    );
    final primary = DsButton(label: primaryLabel, onPressed: onPrimary);
    final buttons = stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [primary, secondary],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpacing.spacing12,
            children: [
              Expanded(child: secondary),
              Expanded(child: primary),
            ],
          );
    if (!divided) return buttons;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.dsColors.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: DsSpacing.spacing16),
        child: buttons,
      ),
    );
  }
}
