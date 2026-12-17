import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/package_assets.dart';

/// Figma component name -> enum value name, typed by hand from the icon
/// list of `component-catalog.md`.
const _catalog = <String, String>{
  'Shared/Icon/Add': 'add',
  'Shared/Icon/Close': 'close',
  'Shared/Icon/Check': 'check',
  'Shared/Icon/Search': 'search',
  'Shared/Icon/Menu': 'menu',
  'Shared/Icon/More Vert': 'moreVert',
  'Shared/Icon/Bell': 'bell',
  'Shared/Icon/Visibility': 'visibility',
  'Shared/Icon/VisibilityOff': 'visibilityOff',
  'Shared/Icon/Remove': 'remove',
  'Shared/Icon/Arrow Back': 'arrowBack',
  'Shared/Icon/Arrow Forward': 'arrowForward',
  'Shared/Icon/Expand More': 'expandMore',
  'Shared/Icon/Expand Less': 'expandLess',
  'Shared/Icon/Person': 'person',
  'Shared/Icon/Feed/Outline': 'feedOutline',
  'Shared/Icon/Feed/Filled': 'feedFilled',
  'Shared/Icon/Plans/Outline': 'plansOutline',
  'Shared/Icon/Plans/Filled': 'plansFilled',
  'Shared/Icon/Chats/Outline': 'chatsOutline',
  'Shared/Icon/Chats/Filled': 'chatsFilled',
  'Shared/Icon/Profile/Outline': 'profileOutline',
  'Shared/Icon/Profile/Filled': 'profileFilled',
  'Shared/Icon/Venus': 'venus',
  'Shared/Icon/Open In New': 'openInNew',
  'Shared/Icon/Clock': 'clock',
  'Shared/Icon/MapPin': 'mapPin',
  'Shared/Icon/Chart': 'chart',
  'Shared/Icon/Bookmark': 'bookmark',
  'Shared/Icon/BookmarkFilled': 'bookmarkFilled',
  'Shared/Icon/Image': 'image',
  'Shared/Icon/Status/Success': 'statusSuccess',
  'Shared/Icon/Status/Error': 'statusError',
  'Shared/Icon/Status/Empty': 'statusEmpty',
  'Shared/Icon/Status/Offline': 'statusOffline',
  'Shared/Icon/Status/Loading': 'statusLoading',
  'Shared/Icon/Info': 'info',
  'Shared/Icon/Warning': 'warning',
  'Shared/Icon/Error': 'error',
  'Shared/Icon/Offline': 'offline',
  'Shared/Icon/Camera': 'camera',
  'Shared/Icon/Settings': 'settings',
  'Shared/Icon/Pencil': 'pencil',
  'Shared/Icon/Trash': 'trash',
  'Shared/Icon/Text': 'text',
  'Shared/Icon/Filter': 'filter',
};

void main() {
  test('each of the 46 catalog icons is exactly one value, none extra', () {
    expect(_catalog, hasLength(46));
    expect(
      {for (final icon in DsIcons.values) icon.figmaName: icon.name},
      _catalog,
    );
    expect(DsIcons.values, hasLength(46));
  });

  test('each asset path is the snake_case of the value name', () {
    for (final icon in DsIcons.values) {
      final snake = icon.name.replaceAllMapped(
        RegExp('[A-Z]'),
        (match) => '_${match.group(0)?.toLowerCase()}',
      );
      expect(icon.assetPath, 'assets/icons/ds/$snake.svg');
    }
  });

  test('the asset folder holds the 46 files of the enum and nothing else', () {
    final files = [
      for (final file in packageDirectory('assets/icons/ds').listSync())
        if (!file.uri.pathSegments.last.startsWith('.'))
          file.uri.pathSegments.last,
    ]..sort();

    expect(
      files,
      [
        for (final icon in DsIcons.values) icon.assetPath.split('/').last,
      ]..sort(),
    );
  });

  test('the files are Figma exports of a 24 x 24 component', () {
    for (final icon in DsIcons.values) {
      final svg = packageFile(icon.assetPath).readAsStringSync();
      final root = RegExp('<svg [^>]*>').stringMatch(svg) ?? '';
      expect(svg, startsWith(root), reason: icon.name);
      expect(root, contains(' width="24"'), reason: icon.name);
      expect(root, contains(' height="24"'), reason: icon.name);
      expect(root, contains(' viewBox="0 0 24 24"'), reason: icon.name);
    }
  });

  test('an outline and its filled glyph are different files', () {
    const pairs = [
      (DsIcons.feedOutline, DsIcons.feedFilled),
      (DsIcons.plansOutline, DsIcons.plansFilled),
      (DsIcons.chatsOutline, DsIcons.chatsFilled),
      (DsIcons.profileOutline, DsIcons.profileFilled),
      (DsIcons.bookmark, DsIcons.bookmarkFilled),
    ];
    for (final (outline, filled) in pairs) {
      final outlineSvg = packageFile(outline.assetPath).readAsStringSync();
      final filledSvg = packageFile(filled.assetPath).readAsStringSync();
      expect(filledSvg, isNot(outlineSvg), reason: filled.name);
      // Only the filled glyph paints an area.
      expect(
        RegExp('<path d="[^"]*" fill=').hasMatch(outlineSvg),
        isFalse,
        reason: outline.name,
      );
      expect(
        RegExp('<path d="[^"]*" fill=').hasMatch(filledSvg),
        isTrue,
        reason: filled.name,
      );
    }
  });
}
