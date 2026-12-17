import 'package:design_system/gen/assets.gen.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The icons of the Figma file, page `00 — Foundations`: one value per
/// `Shared/Icon/*` component, named after it in lowerCamelCase. Outline and
/// filled glyphs are separate values because Figma models them as separate
/// components.
///
/// Render a value with `DsIcon`. The SVG files are unmodified Figma
/// exports, referenced through the generated `Assets` (flutter_gen), so a
/// missing or renamed file is a compile error. To add an icon, export its
/// component, run the generator, declare the value here and it appears on
/// the Icons page of the Widgetbook catalogue.
enum DsIcons {
  add('Shared/Icon/Add'),
  close('Shared/Icon/Close'),
  check('Shared/Icon/Check'),
  search('Shared/Icon/Search'),
  menu('Shared/Icon/Menu'),
  moreVert('Shared/Icon/More Vert'),
  bell('Shared/Icon/Bell'),
  visibility('Shared/Icon/Visibility'),
  visibilityOff('Shared/Icon/VisibilityOff'),
  remove('Shared/Icon/Remove'),
  arrowBack('Shared/Icon/Arrow Back'),
  arrowForward('Shared/Icon/Arrow Forward'),
  expandMore('Shared/Icon/Expand More'),
  expandLess('Shared/Icon/Expand Less'),
  person('Shared/Icon/Person'),
  feedOutline('Shared/Icon/Feed/Outline'),
  feedFilled('Shared/Icon/Feed/Filled'),
  plansOutline('Shared/Icon/Plans/Outline'),
  plansFilled('Shared/Icon/Plans/Filled'),
  chatsOutline('Shared/Icon/Chats/Outline'),
  chatsFilled('Shared/Icon/Chats/Filled'),
  profileOutline('Shared/Icon/Profile/Outline'),
  profileFilled('Shared/Icon/Profile/Filled'),
  venus('Shared/Icon/Venus'),
  openInNew('Shared/Icon/Open In New'),
  clock('Shared/Icon/Clock'),
  mapPin('Shared/Icon/MapPin'),
  chart('Shared/Icon/Chart'),
  bookmark('Shared/Icon/Bookmark'),
  bookmarkFilled('Shared/Icon/BookmarkFilled'),
  image('Shared/Icon/Image'),
  statusSuccess('Shared/Icon/Status/Success'),
  statusError('Shared/Icon/Status/Error'),
  statusEmpty('Shared/Icon/Status/Empty'),
  statusOffline('Shared/Icon/Status/Offline'),
  statusLoading('Shared/Icon/Status/Loading'),
  info('Shared/Icon/Info'),
  warning('Shared/Icon/Warning'),
  error('Shared/Icon/Error'),
  offline('Shared/Icon/Offline'),
  camera('Shared/Icon/Camera'),
  settings('Shared/Icon/Settings'),
  pencil('Shared/Icon/Pencil'),
  trash('Shared/Icon/Trash'),
  text('Shared/Icon/Text'),
  filter('Shared/Icon/Filter');

  const DsIcons(this.figmaName);

  static const _assets = $AssetsIconsDsGen();

  /// The package that bundles the icon assets.
  static const String package = Assets.package;

  /// Name of the Figma component, for example `Shared/Icon/Arrow Back`.
  final String figmaName;

  /// Reads and parses the SVG files of [icons] into the flutter_svg cache.
  ///
  /// `DsIcon` then finds the parsed icon in memory instead of reading the
  /// asset bundle and parsing the file after its first build, so the icon
  /// shows at once. Await it before `runApp` with the icons of the first
  /// screen (bottom navigation, app bars). The cache key matches `DsIcon`
  /// because neither sets an `SvgTheme`. An icon that fails to load is
  /// skipped here; `DsIcon` loads it again and reports the error itself.
  static Future<void> precache(Iterable<DsIcons> icons) => Future.wait([
    for (final icon in icons)
      SvgAssetLoader(
        icon.assetPath,
        packageName: package,
      ).loadBytes(null).then<void>((_) {}, onError: (Object _) {}),
  ]);

  /// Generated reference to the SVG file of this icon.
  SvgGenImage get asset => switch (this) {
    DsIcons.add => _assets.add,
    DsIcons.close => _assets.close,
    DsIcons.check => _assets.check,
    DsIcons.search => _assets.search,
    DsIcons.menu => _assets.menu,
    DsIcons.moreVert => _assets.moreVert,
    DsIcons.bell => _assets.bell,
    DsIcons.visibility => _assets.visibility,
    DsIcons.visibilityOff => _assets.visibilityOff,
    DsIcons.remove => _assets.remove,
    DsIcons.arrowBack => _assets.arrowBack,
    DsIcons.arrowForward => _assets.arrowForward,
    DsIcons.expandMore => _assets.expandMore,
    DsIcons.expandLess => _assets.expandLess,
    DsIcons.person => _assets.person,
    DsIcons.feedOutline => _assets.feedOutline,
    DsIcons.feedFilled => _assets.feedFilled,
    DsIcons.plansOutline => _assets.plansOutline,
    DsIcons.plansFilled => _assets.plansFilled,
    DsIcons.chatsOutline => _assets.chatsOutline,
    DsIcons.chatsFilled => _assets.chatsFilled,
    DsIcons.profileOutline => _assets.profileOutline,
    DsIcons.profileFilled => _assets.profileFilled,
    DsIcons.venus => _assets.venus,
    DsIcons.openInNew => _assets.openInNew,
    DsIcons.clock => _assets.clock,
    DsIcons.mapPin => _assets.mapPin,
    DsIcons.chart => _assets.chart,
    DsIcons.bookmark => _assets.bookmark,
    DsIcons.bookmarkFilled => _assets.bookmarkFilled,
    DsIcons.image => _assets.image,
    DsIcons.statusSuccess => _assets.statusSuccess,
    DsIcons.statusError => _assets.statusError,
    DsIcons.statusEmpty => _assets.statusEmpty,
    DsIcons.statusOffline => _assets.statusOffline,
    DsIcons.statusLoading => _assets.statusLoading,
    DsIcons.info => _assets.info,
    DsIcons.warning => _assets.warning,
    DsIcons.error => _assets.error,
    DsIcons.offline => _assets.offline,
    DsIcons.camera => _assets.camera,
    DsIcons.settings => _assets.settings,
    DsIcons.pencil => _assets.pencil,
    DsIcons.trash => _assets.trash,
    DsIcons.text => _assets.text,
    DsIcons.filter => _assets.filter,
  };

  /// Path of the SVG file inside the [package].
  String get assetPath => asset.path;
}
