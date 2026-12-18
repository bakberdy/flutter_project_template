import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The 49 Figma `Schemes/*` roles and the brand pair, in the colors of
/// the active theme.
class PalettePage extends StatelessWidget {
  const PalettePage({super.key});

  static const String name = 'Palette';
  static const String _source = 'Figma collection M3 · Schemes/*';

  static final List<(String, Color Function(BuildContext))> _tokens = [
    ('Schemes/Primary', (c) => c.dsColors.primary),
    ('Schemes/On Primary', (c) => c.dsColors.onPrimary),
    ('Schemes/Primary Container', (c) => c.dsColors.primaryContainer),
    ('Schemes/On Primary Container', (c) => c.dsColors.onPrimaryContainer),
    ('Schemes/Secondary', (c) => c.dsColors.secondary),
    ('Schemes/On Secondary', (c) => c.dsColors.onSecondary),
    ('Schemes/Secondary Container', (c) => c.dsColors.secondaryContainer),
    (
      'Schemes/On Secondary Container',
      (c) => c.dsColors.onSecondaryContainer,
    ),
    ('Schemes/Tertiary', (c) => c.dsColors.tertiary),
    ('Schemes/On Tertiary', (c) => c.dsColors.onTertiary),
    ('Schemes/Tertiary Container', (c) => c.dsColors.tertiaryContainer),
    ('Schemes/On Tertiary Container', (c) => c.dsColors.onTertiaryContainer),
    ('Schemes/Error', (c) => c.dsColors.error),
    ('Schemes/On Error', (c) => c.dsColors.onError),
    ('Schemes/Error Container', (c) => c.dsColors.errorContainer),
    ('Schemes/On Error Container', (c) => c.dsColors.onErrorContainer),
    // Material deprecated the next two roles and Surface Variant, so the
    // scheme does not carry them; they are read from the palette.
    ('Schemes/Background', (c) => _palette(c).background),
    ('Schemes/On Background', (c) => _palette(c).onBackground),
    ('Schemes/Surface', (c) => c.dsColors.surface),
    ('Schemes/On Surface', (c) => c.dsColors.onSurface),
    ('Schemes/Surface Variant', (c) => _palette(c).surfaceVariant),
    ('Schemes/On Surface Variant', (c) => c.dsColors.onSurfaceVariant),
    ('Schemes/Outline', (c) => c.dsColors.outline),
    ('Schemes/Outline Variant', (c) => c.dsColors.outlineVariant),
    ('Schemes/Inverse Surface', (c) => c.dsColors.inverseSurface),
    ('Schemes/Inverse On Surface', (c) => c.dsColors.onInverseSurface),
    ('Schemes/Inverse Primary', (c) => c.dsColors.inversePrimary),
    ('Schemes/Surface Tint', (c) => c.dsColors.surfaceTint),
    ('Schemes/Shadow', (c) => c.dsColors.shadow),
    ('Schemes/Scrim', (c) => c.dsColors.scrim),
    ('Schemes/Surface Dim', (c) => c.dsColors.surfaceDim),
    ('Schemes/Surface Bright', (c) => c.dsColors.surfaceBright),
    (
      'Schemes/Surface Container Lowest',
      (c) => c.dsColors.surfaceContainerLowest,
    ),
    ('Schemes/Surface Container Low', (c) => c.dsColors.surfaceContainerLow),
    ('Schemes/Surface Container', (c) => c.dsColors.surfaceContainer),
    (
      'Schemes/Surface Container High',
      (c) => c.dsColors.surfaceContainerHigh,
    ),
    (
      'Schemes/Surface Container Highest',
      (c) => c.dsColors.surfaceContainerHighest,
    ),
    ('Schemes/Primary Fixed', (c) => c.dsColors.primaryFixed),
    ('Schemes/Primary Fixed Dim', (c) => c.dsColors.primaryFixedDim),
    ('Schemes/On Primary Fixed', (c) => c.dsColors.onPrimaryFixed),
    (
      'Schemes/On Primary Fixed Variant',
      (c) => c.dsColors.onPrimaryFixedVariant,
    ),
    ('Schemes/Secondary Fixed', (c) => c.dsColors.secondaryFixed),
    ('Schemes/Secondary Fixed Dim', (c) => c.dsColors.secondaryFixedDim),
    ('Schemes/On Secondary Fixed', (c) => c.dsColors.onSecondaryFixed),
    (
      'Schemes/On Secondary Fixed Variant',
      (c) => c.dsColors.onSecondaryFixedVariant,
    ),
    ('Schemes/Tertiary Fixed', (c) => c.dsColors.tertiaryFixed),
    ('Schemes/Tertiary Fixed Dim', (c) => c.dsColors.tertiaryFixedDim),
    ('Schemes/On Tertiary Fixed', (c) => c.dsColors.onTertiaryFixed),
    (
      'Schemes/On Tertiary Fixed Variant',
      (c) => c.dsColors.onTertiaryFixedVariant,
    ),
    ('Schemes/Brand', (c) => c.dsBrand.brand),
    ('Schemes/On Brand', (c) => c.dsBrand.onBrand),
  ];

  static DsPalette _palette(BuildContext context) =>
      context.dsColors.brightness == Brightness.dark
      ? DsPalette.dark
      : DsPalette.light;

  static String _hex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) => FoundationPage(
    heading: name,
    source: _source,
    tiles: [
      for (final (figmaName, read) in _tokens)
        TokenTile(
          figmaName: figmaName,
          value: _hex(read(context)),
          leading: _Swatch(read(context)),
        ),
    ],
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: DsSpacing.spacing64,
    height: DsSpacing.spacing48,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: DsShape.radiusSmall,
        border: Border.all(
          color: context.dsColors.outlineVariant,
          // Stated on purpose: the outline is a token, not a default.
          // ignore: avoid_redundant_argument_values
          width: DsSize.strokeDefault,
        ),
      ),
    ),
  );
}
