import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/elevation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/icons_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/palette_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/shape_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/spacing_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/type_scale_page.dart';
import 'package:design_system_widgetbook/src/catalogue_devices.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// The design system catalogue.
///
/// The directory tree mirrors the code layout (`Base` / `Product`, then
/// Common / Mobile); [CatalogueTree] places every component.
class DesignSystemWidgetbook extends StatelessWidget {
  const DesignSystemWidgetbook({this.initialRoute = '/', super.key});

  /// Widgetbook route opened first, for example
  /// `/?path=base/foundation/palette/palette`.
  final String initialRoute;

  static const String lightThemeName = 'Light';
  static const String darkThemeName = 'Dark';

  @override
  Widget build(BuildContext context) => Widgetbook(
    initialRoute: initialRoute,
    appBuilder: (context, child) => _CatalogueApp(child: child),
    addons: [
      // Every use case is drawn in the frame of a phone; the picker switches
      // between iPhones and Android phones.
      ViewportAddon(CatalogueDevices.all),
      // `MaterialThemeAddon` takes the `ThemeData` of `flutter/material.dart`,
      // a different type from the `material_ui` one `DsTheme` returns.
      ThemeAddon<ThemeData>(
        themes: [
          WidgetbookTheme(name: lightThemeName, data: DsTheme.light()),
          WidgetbookTheme(name: darkThemeName, data: DsTheme.dark()),
        ],
        themeBuilder: (context, theme, child) =>
            _CatalogueTheme(data: theme, child: child),
      ),
    ],
    directories: _directories(),
  );

  static List<WidgetbookNode> _directories() => [
    WidgetbookFolder(
      name: CatalogueTree.base,
      children: [
        WidgetbookFolder(
          name: CatalogueTree.foundation,
          children: [
            _page(PalettePage.name, const PalettePage()),
            _page(TypeScalePage.name, const TypeScalePage()),
            _page(SpacingPage.name, const SpacingPage()),
            _page(ShapePage.name, const ShapePage()),
            _page(ElevationPage.name, const ElevationPage()),
            _page(IconsPage.name, const IconsPage()),
          ],
        ),
        ..._platforms(CatalogueTree.base),
      ],
    ),
    WidgetbookFolder(
      name: CatalogueTree.product,
      children: _platforms(CatalogueTree.product),
    ),
  ];

  /// The Common / Mobile folders of [root].
  static List<WidgetbookFolder> _platforms(String root) => [
    for (final platform in CatalogueTree.platforms)
      WidgetbookFolder(
        name: platform,
        children: CatalogueTree.folders(root, platform),
      ),
  ];

  /// A component with a single use case; Widgetbook lists it as one entry.
  static WidgetbookComponent _page(String name, Widget page) =>
      WidgetbookComponent(
        name: name,
        useCases: [WidgetbookUseCase.child(name: name, child: page)],
      );
}

/// The app around every use case. `material_ui`'s `MaterialApp`, because
/// Widgetbook's own app builders use `flutter/material.dart`.
class _CatalogueApp extends StatelessWidget {
  const _CatalogueApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: DsTheme.light(),
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      DesignSystemLocalizations.delegate,
      SharedLocalizations.delegate,
    ],
    // The locales of both catalogued packages.
    supportedLocales: {
      ...DesignSystemLocalizations.supportedLocales,
      ...SharedLocalizations.supportedLocales,
    }.toList(),
    home: child,
  );
}

/// Applies the theme selected in the theme addon to a use case.
class _CatalogueTheme extends StatelessWidget {
  const _CatalogueTheme({required this.data, required this.child});

  final ThemeData data;
  final Widget child;

  /// The platform comes from the viewport (an iPhone or an Android phone),
  /// not from the cached theme, which holds the host platform; the native
  /// pickers and the transitions follow it.
  @override
  Widget build(BuildContext context) => Theme(
    data: data.copyWith(platform: context.dsPlatform),
    child: _CatalogueSurface(child: child),
  );
}

/// Paints the surface of the selected theme behind a use case.
class _CatalogueSurface extends StatelessWidget {
  const _CatalogueSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Material(color: context.dsColors.surface, child: child);
}
