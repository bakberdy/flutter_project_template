import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Figma effect styles `Elevation/0`, `M3/Elevation Light|Dark/1–5`
/// and `Focus/Indicator`, painted from the active theme.
class ElevationPage extends StatelessWidget {
  const ElevationPage({super.key});

  static const String name = 'Elevation';
  static const String _source =
      'Figma effect styles · y / blur / spread / shadow opacity';
  static const String _level0Name = 'Elevation/0';
  static const String _lightStyles = 'M3/Elevation Light';
  static const String _darkStyles = 'M3/Elevation Dark';
  static const String _focusName = 'Focus/Indicator';
  static const String _noShadow = 'none';

  static String _describe(List<DsElevationShadow> shadows) => shadows.isEmpty
      ? _noShadow
      : shadows
            .map(
              (shadow) =>
                  '${formatTokenNumber(shadow.y)} / '
                  '${formatTokenNumber(shadow.blur)} / '
                  '${formatTokenNumber(shadow.spread)} / '
                  '${(shadow.opacity * 100).round()} %',
            )
            .join('  +  ');

  @override
  Widget build(BuildContext context) {
    final elevations = context.dsElevations;
    final styles = context.dsColors.brightness == Brightness.dark
        ? _darkStyles
        : _lightStyles;
    final levels = [
      (_level0Name, DsElevation.level0, elevations.level0),
      ('$styles/1', DsElevation.level1, elevations.level1),
      ('$styles/2', DsElevation.level2, elevations.level2),
      ('$styles/3', DsElevation.level3, elevations.level3),
      ('$styles/4', DsElevation.level4, elevations.level4),
      ('$styles/5', DsElevation.level5, elevations.level5),
    ];

    return FoundationPage(
      heading: name,
      source: _source,
      tiles: [
        for (final (figmaName, token, shadows) in levels)
          TokenTile(
            figmaName: figmaName,
            value: _describe(token),
            leading: _Surface(
              decoration: BoxDecoration(
                color: context.dsColors.surfaceContainerLow,
                borderRadius: DsShape.radiusMedium,
                boxShadow: shadows,
              ),
            ),
          ),
        TokenTile(
          figmaName: _focusName,
          value:
              '${formatTokenNumber(DsFocus.width)} dp ring · '
              'offset ${formatTokenNumber(DsFocus.offset)}',
          leading: _Surface(
            decoration: ShapeDecoration(
              color: context.dsColors.surfaceContainerLow,
              shape: DsShape.shapeMedium.copyWith(
                side: elevations.focusIndicator,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The box an effect style is painted on, with room for its shadow.
class _Surface extends StatelessWidget {
  const _Surface({required this.decoration});

  final Decoration decoration;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(DsSpacing.spacing12),
    child: SizedBox(
      width: DsSpacing.spacing64 + DsSpacing.spacing64,
      height: DsSpacing.spacing64,
      child: DecoratedBox(decoration: decoration),
    ),
  );
}
