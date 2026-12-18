import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The 15 base and 15 emphasized Figma `M3/*` text styles of the active
/// theme.
class TypeScalePage extends StatelessWidget {
  const TypeScalePage({super.key});

  static const String name = 'Type scale';
  static const String _source =
      'Figma text styles M3/* · size / line height · weight';
  static const String _sample = 'The quick brown fox jumps over the lazy dog';

  // The fallbacks only satisfy the nullable `TextTheme` slots; `DsTheme`
  // fills every slot.
  static final List<(String, TextStyle Function(BuildContext))> _tokens = [
    (
      'M3/display/large',
      (c) => c.dsText.displayLarge ?? DsTypeScale.displayLarge,
    ),
    (
      'M3/display/medium',
      (c) => c.dsText.displayMedium ?? DsTypeScale.displayMedium,
    ),
    (
      'M3/display/small',
      (c) => c.dsText.displaySmall ?? DsTypeScale.displaySmall,
    ),
    (
      'M3/headline/large',
      (c) => c.dsText.headlineLarge ?? DsTypeScale.headlineLarge,
    ),
    (
      'M3/headline/medium',
      (c) => c.dsText.headlineMedium ?? DsTypeScale.headlineMedium,
    ),
    (
      'M3/headline/small',
      (c) => c.dsText.headlineSmall ?? DsTypeScale.headlineSmall,
    ),
    (
      'M3/title/large',
      (c) => c.dsText.titleLarge ?? DsTypeScale.titleLarge,
    ),
    (
      'M3/title/medium',
      (c) => c.dsText.titleMedium ?? DsTypeScale.titleMedium,
    ),
    (
      'M3/title/small',
      (c) => c.dsText.titleSmall ?? DsTypeScale.titleSmall,
    ),
    (
      'M3/label/large',
      (c) => c.dsText.labelLarge ?? DsTypeScale.labelLarge,
    ),
    (
      'M3/label/medium',
      (c) => c.dsText.labelMedium ?? DsTypeScale.labelMedium,
    ),
    (
      'M3/label/small',
      (c) => c.dsText.labelSmall ?? DsTypeScale.labelSmall,
    ),
    (
      'M3/body/large',
      (c) => c.dsText.bodyLarge ?? DsTypeScale.bodyLarge,
    ),
    (
      'M3/body/medium',
      (c) => c.dsText.bodyMedium ?? DsTypeScale.bodyMedium,
    ),
    (
      'M3/body/small',
      (c) => c.dsText.bodySmall ?? DsTypeScale.bodySmall,
    ),
    ('M3/display/large-emphasized', (c) => c.dsTextEmphasized.displayLarge),
    (
      'M3/display/medium-emphasized',
      (c) => c.dsTextEmphasized.displayMedium,
    ),
    ('M3/display/small-emphasized', (c) => c.dsTextEmphasized.displaySmall),
    (
      'M3/headline/large-emphasized',
      (c) => c.dsTextEmphasized.headlineLarge,
    ),
    (
      'M3/headline/medium-emphasized',
      (c) => c.dsTextEmphasized.headlineMedium,
    ),
    (
      'M3/headline/small-emphasized',
      (c) => c.dsTextEmphasized.headlineSmall,
    ),
    ('M3/title/large-emphasized', (c) => c.dsTextEmphasized.titleLarge),
    ('M3/title/medium-emphasized', (c) => c.dsTextEmphasized.titleMedium),
    ('M3/title/small-emphasized', (c) => c.dsTextEmphasized.titleSmall),
    ('M3/label/large-emphasized', (c) => c.dsTextEmphasized.labelLarge),
    ('M3/label/medium-emphasized', (c) => c.dsTextEmphasized.labelMedium),
    ('M3/label/small-emphasized', (c) => c.dsTextEmphasized.labelSmall),
    ('M3/body/large-emphasized', (c) => c.dsTextEmphasized.bodyLarge),
    ('M3/body/medium-emphasized', (c) => c.dsTextEmphasized.bodyMedium),
    ('M3/body/small-emphasized', (c) => c.dsTextEmphasized.bodySmall),
  ];

  /// `57/64 · 400`: font size, line height in dp and weight.
  static String _describe(TextStyle style) {
    final size = style.fontSize ?? 0;
    final lineHeight = size * (style.height ?? 1);
    final weight = style.fontWeight?.value ?? 0;
    return '${formatTokenNumber(size)}/'
        '${formatTokenNumber(lineHeight.roundToDouble())} · $weight';
  }

  @override
  Widget build(BuildContext context) => FoundationPage(
    heading: name,
    source: _source,
    tiles: [
      for (final (figmaName, read) in _tokens)
        TokenTile(
          figmaName: figmaName,
          value: _describe(read(context)),
          sample: Text(_sample, style: read(context)),
        ),
    ],
  );
}
