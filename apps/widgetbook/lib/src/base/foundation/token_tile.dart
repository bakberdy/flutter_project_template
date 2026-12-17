import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Formats a token number without a trailing `.0`: `16`, `-0.25`.
String formatTokenNumber(double value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';

/// One token on a foundation page: its Figma name and value next to a
/// rendering. [leading] sits before the texts, [sample] under them.
class TokenTile extends StatelessWidget {
  const TokenTile({
    required this.figmaName,
    required this.value,
    this.leading,
    this.sample,
    super.key,
  });

  final String figmaName;
  final String value;
  final Widget? leading;
  final Widget? sample;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final sample = this.sample;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.spacing12),
      child: Row(
        children: [
          if (leading != null) ...[
            leading,
            const SizedBox(width: DsSpacing.spacing24),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(figmaName, style: context.dsText.titleSmall),
                Text(
                  value,
                  style: context.dsText.bodySmall?.copyWith(
                    color: context.dsColors.onSurfaceVariant,
                  ),
                ),
                if (sample != null) ...[
                  const SizedBox(height: DsSpacing.spacing8),
                  sample,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
