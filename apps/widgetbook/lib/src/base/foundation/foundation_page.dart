import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Layout shared by the foundation pages: a heading, the Figma source of
/// the tokens and one tile per token.
class FoundationPage extends StatelessWidget {
  const FoundationPage({
    required this.heading,
    required this.source,
    required this.tiles,
    super.key,
  });

  final String heading;
  final String source;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(DsSpacing.spacing24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: context.dsTextEmphasized.headlineSmall),
        const SizedBox(height: DsSpacing.spacing4),
        Text(
          source,
          style: context.dsText.bodyMedium?.copyWith(
            color: context.dsColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: DsSpacing.spacing16),
        ...tiles,
      ],
    ),
  );
}
