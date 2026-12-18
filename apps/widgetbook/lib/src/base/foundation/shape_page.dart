import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The 10 corners of the Figma collection `Shape/Corner/*`.
class ShapePage extends StatelessWidget {
  const ShapePage({super.key});

  static const String name = 'Shape';
  static const String _source = 'Figma collection Shape · Corner/*';

  static const List<(String, double, ShapeBorder)> _tokens = [
    ('Shape/Corner/None', DsShape.none, DsShape.shapeNone),
    (
      'Shape/Corner/Extra-small',
      DsShape.extraSmall,
      DsShape.shapeExtraSmall,
    ),
    ('Shape/Corner/Small', DsShape.small, DsShape.shapeSmall),
    ('Shape/Corner/Medium', DsShape.medium, DsShape.shapeMedium),
    ('Shape/Corner/Large', DsShape.large, DsShape.shapeLarge),
    (
      'Shape/Corner/Large-increased',
      DsShape.largeIncreased,
      DsShape.shapeLargeIncreased,
    ),
    (
      'Shape/Corner/Extra-large',
      DsShape.extraLarge,
      DsShape.shapeExtraLarge,
    ),
    (
      'Shape/Corner/Extra-large-increased',
      DsShape.extraLargeIncreased,
      DsShape.shapeExtraLargeIncreased,
    ),
    (
      'Shape/Corner/Extra-extra-large',
      DsShape.extraExtraLarge,
      DsShape.shapeExtraExtraLarge,
    ),
    ('Shape/Corner/Full', DsShape.full, DsShape.shapeFull),
  ];

  @override
  Widget build(BuildContext context) => FoundationPage(
    heading: name,
    source: _source,
    tiles: [
      for (final (figmaName, value, shape) in _tokens)
        TokenTile(
          figmaName: figmaName,
          value: '${formatTokenNumber(value)} dp',
          leading: SizedBox(
            width: DsSpacing.spacing64 + DsSpacing.spacing64,
            height: DsSpacing.spacing64 + DsSpacing.spacing32,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: context.dsColors.primaryContainer,
                shape: shape,
              ),
            ),
          ),
        ),
    ],
  );
}
