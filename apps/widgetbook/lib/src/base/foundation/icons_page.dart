import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Every icon of the design system, straight from `DsIcons.values`: a new
/// icon appears here without a second list.
class IconsPage extends StatelessWidget {
  const IconsPage({super.key});

  static const String name = 'Icons';
  static const String _source =
      'Figma page 00 — Foundations · Shared/Icon/* · 24 dp';

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(color: context.dsColors.onSurface),
    child: FoundationPage(
      heading: name,
      source: _source,
      tiles: [
        for (final icon in DsIcons.values)
          TokenTile(
            figmaName: icon.figmaName,
            value: 'DsIcons.${icon.name}',
            leading: DsIcon(icon),
          ),
      ],
    ),
  );
}
