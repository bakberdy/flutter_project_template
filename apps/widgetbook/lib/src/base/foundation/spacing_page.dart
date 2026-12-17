import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The 12 steps of the Figma collection `Spacing`.
class SpacingPage extends StatelessWidget {
  const SpacingPage({super.key});

  static const String name = 'Spacing';
  static const String _source = 'Figma collection Spacing';

  static const List<(String, double)> _tokens = [
    ('spacing/0', DsSpacing.spacing0),
    ('spacing/2', DsSpacing.spacing2),
    ('spacing/4', DsSpacing.spacing4),
    ('spacing/8', DsSpacing.spacing8),
    ('spacing/12', DsSpacing.spacing12),
    ('spacing/16', DsSpacing.spacing16),
    ('spacing/20', DsSpacing.spacing20),
    ('spacing/24', DsSpacing.spacing24),
    ('spacing/32', DsSpacing.spacing32),
    ('spacing/40', DsSpacing.spacing40),
    ('spacing/48', DsSpacing.spacing48),
    ('spacing/64', DsSpacing.spacing64),
  ];

  @override
  Widget build(BuildContext context) => FoundationPage(
    heading: name,
    source: _source,
    tiles: [
      for (final (figmaName, value) in _tokens)
        TokenTile(
          figmaName: figmaName,
          value: '${formatTokenNumber(value)} dp',
          leading: _Bar(value),
        ),
    ],
  );
}

/// A bar as wide as the spacing, in a slot as wide as the largest step so
/// the texts of all rows line up.
class _Bar extends StatelessWidget {
  const _Bar(this.width);

  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: DsSpacing.spacing64,
    height: DsSpacing.spacing24,
    child: Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: width,
        height: DsSpacing.spacing24,
        child: ColoredBox(color: context.dsBrand.brand),
      ),
    ),
  );
}
