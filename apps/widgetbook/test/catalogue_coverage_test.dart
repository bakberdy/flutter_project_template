import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Public widgets of the six barrels that have no use case of their own,
/// with the reason. Every other public widget (see [_unprefixedWidgets]) must
/// be named in a `.dart` file under `apps/widgetbook/lib` (CAP-14).
const _notInCatalogue = <String, String>{
  'AccountMenu':
      'Product page removed with the cut; add one back with the shared story.',
  'AuthHero':
      'Product page removed with the cut; add one back with the shared story.',
  'LogoutOptions':
      'Product page removed with the cut; add one back with the shared story.',
  'NotificationItem':
      'Product page removed with the cut; add one back with the shared story.',
  'OtpLimitDialog':
      'Product page removed with the cut; add one back with the shared story.',
  'ProfileHeader':
      'Product page removed with the cut; add one back with the shared story.',
  'RegistrationWall':
      'Product page removed with the cut; add one back with the shared story.',
  'DsArrowFocusGroup':
      'Keyboard-focus helper without a look of its own; shown through the '
      'shell use cases.',
  'DsAuthHeroArt': 'Art of the AuthHero; shown in the AuthHero use case.',
  'DsCoverArt':
      'Default profile cover art; shown in the ProfileHeader use case.',
  'DsRecoloredSvg':
      'Recolouring picture inside DsIllustration, DsAuthHeroArt and '
      'DsCoverArt; shown through them.',
  'DsFieldInput':
      'Bare input inside the fields and the message composer; shown '
      'through them.',
  'OverscrollPin':
      'Scroll helper without a look of its own; holds the top of a screen '
      'in place while the page is pulled.',
  'DsPressable':
      'Interaction frame without a look of its own; shown in every product '
      'row use case.',
  'DsRefreshIndicator':
      'Pull-to-refresh wrapper around a scroll view; its spinner shows in '
      'the screens that refresh.',
  'DsSkeletonBone':
      'Building block of custom skeleton layouts, sized by the real content '
      'it stands in for; its look is the Skeleton use case.',
  'DsShimmerScope':
      'Animation scope of the skeletons; shown in the Skeleton use case.',
};

/// Public widgets of the six barrels that were never part of the catalogue
/// check: the infrastructure widgets (listeners, scopes, guards, route
/// blockers). They never carried the design-system
/// or product prefix, so the former prefix filter skipped them. The check
/// selects widgets by the package that declares them, so they are excluded
/// here by name, with no catalogue page. A name that is no longer a public
/// widget of the barrels fails the test.
const _unprefixedWidgets = <String, String>{
  'CoreNavigationListener': 'Listener without a look of its own.',
  'CurrentViewerScope': 'Inherited scope without a look of its own.',
  'DebugOverlay': 'Debug tooling; not a catalogue component.',
  'GuestWall': 'Gate wrapper without a look of its own.',
  'InterfaceLanguageListener': 'Listener without a look of its own.',
  'MainTabReselectionScope': 'Scope without a look of its own.',
  'MainTabScrollToTop': 'Scroll helper without a look of its own.',
  'MainTabTickerMode': 'Ticker helper without a look of its own.',
  'RouteEntryInputBlocker': 'Input blocker without a look of its own.',
  'ScreenReturnListener': 'Listener without a look of its own.',
  'SystemBrightnessObserver': 'Observer without a look of its own.',
  'ViewerChangeListener': 'Listener without a look of its own.',
};

void main() {
  test('every public widget of the six barrels is in the catalogue', () {
    final workspace = _workspaceRoot();
    final allPublic = {
      for (final MapEntry(key: package, value: barrels) in _barrels.entries)
        ..._publicWidgets(package, [
          for (final barrel in barrels)
            File('${workspace.path}/modules/$package/lib/$barrel'),
        ]),
    };
    final widgets = allPublic.difference(_unprefixedWidgets.keys.toSet());
    final catalogue = _catalogueSource(
      Directory('${workspace.path}/apps/widgetbook/lib'),
    );
    bool referenced(String name) =>
        RegExp('\\b${RegExp.escape(name)}\\b').hasMatch(catalogue);

    expect(widgets, isNotEmpty, reason: 'the barrels were not parsed');

    final stale = [
      for (final name in _unprefixedWidgets.keys)
        if (!allPublic.contains(name)) name,
    ]..sort();
    final missing = [
      for (final name in widgets)
        if (!_notInCatalogue.containsKey(name) && !referenced(name)) name,
    ]..sort();
    final staleAllowed = [
      for (final name in _notInCatalogue.keys)
        if (!widgets.contains(name) || referenced(name)) name,
    ]..sort();

    expect(
      missing,
      isEmpty,
      reason:
          'Add a Widgetbook use case for these widgets, or list them in '
          '_notInCatalogue with a reason.',
    );
    expect(
      stale,
      isEmpty,
      reason: 'These _unprefixedWidgets entries are no longer public widgets.',
    );
    expect(
      staleAllowed,
      isEmpty,
      reason:
          'These _notInCatalogue entries are now referenced in the '
          'catalogue or no longer exist; remove them.',
    );
  });
}

/// The workspace root: `flutter test` runs from the package directory or
/// from the workspace root.
Directory _workspaceRoot() {
  for (final candidate in [Directory.current, Directory('../..')]) {
    final barrel = File(
      '${candidate.path}/modules/design_system/lib/design_system.dart',
    );
    if (barrel.existsSync()) return candidate.absolute;
  }
  fail(
    'Workspace root not found from ${Directory.current.path}; run the test '
    'from apps/widgetbook or the workspace root.',
  );
}

/// The UI barrels of each catalogued package: the overall barrel plus one
/// barrel per platform.
const _barrels = <String, List<String>>{
  'design_system': ['design_system.dart', 'ui_mobile.dart'],
  'shared': ['shared.dart', 'ui_mobile.dart'],
};

/// `export 'uri' show A, B hide C;` with either quote style.
final _export = RegExp(r'''export\s+(['"])([^'"]+)\1([^;]*);''');

/// `class Name<…> … extends Base<…>`, also across line breaks.
final _classDeclaration = RegExp(
  r'(?:^|[;}\s])(?:(?:abstract|base|final|sealed|interface)\s+)*class\s+'
  r'(\w+)\b[^{;=]*?\bextends\s+(\w+)',
);

/// Every public widget exported by the [barrels] of [package],
/// following nested re-exports inside the package and applying `show` /
/// `hide`. A widget is a class whose superclass, directly or through other
/// classes of the package, is a `…Widget` or an `Inherited…` class.
Set<String> _publicWidgets(String package, List<File> barrels) {
  final superclassOf = <String, String>{};
  final exported = <String>{};
  for (final barrel in barrels) {
    expect(barrel.existsSync(), isTrue, reason: '${barrel.path} is missing');
    exported.addAll(
      _exportedNames(
        barrel.absolute,
        barrel.parent.absolute,
        package,
        superclassOf,
        {},
      ),
    );
  }

  final widgets = <String, bool>{};
  bool isWidget(String name, Set<String> seen) {
    final known = widgets[name];
    if (known != null) return known;
    final base = superclassOf[name];
    final result =
        base != null &&
        !seen.contains(name) &&
        (base.endsWith('Widget') ||
            base.startsWith('Inherited') ||
            isWidget(base, {...seen, name}));
    return widgets[name] = result;
  }

  return {
    for (final name in exported)
      if (!name.startsWith('_') && isWidget(name, const {})) name,
  };
}

/// Top-level class names visible through [file]: its own classes plus what
/// its exports re-export. Fills [superclassOf] for every file read.
Set<String> _exportedNames(
  File file,
  Directory lib,
  String package,
  Map<String, String> superclassOf,
  Set<String> visiting,
) {
  if (!file.existsSync() || !visiting.add(file.path)) return {};
  final source = _stripComments(file.readAsStringSync());

  final names = <String>{};
  for (final match in _classDeclaration.allMatches(source)) {
    final (name, base) = (match.group(1), match.group(2));
    if (name == null || base == null) continue;
    superclassOf[name] = base;
    names.add(name);
  }

  final packagePrefix = 'package:$package/';
  for (final match in _export.allMatches(source)) {
    final uri = match.group(2) ?? '';
    final File target;
    if (uri.startsWith(packagePrefix)) {
      target = File('${lib.path}/${uri.substring(packagePrefix.length)}');
    } else if (uri.contains(':')) {
      continue;
    } else {
      target = File.fromUri(file.uri.resolve(uri));
    }
    var reexported = _exportedNames(
      target,
      lib,
      package,
      superclassOf,
      visiting,
    );
    final combinators = match.group(3) ?? '';
    final show = _combinator('show', combinators);
    final hide = _combinator('hide', combinators);
    if (show != null) reexported = reexported.intersection(show);
    if (hide != null) reexported = reexported.difference(hide);
    names.addAll(reexported);
  }
  return names;
}

/// The names of a `show` or `hide` clause, or null when there is none.
Set<String>? _combinator(String keyword, String combinators) {
  final clause = RegExp(
    '\\b$keyword\\s+([\\w\\s,]+?)(?=\\b(?:show|hide)\\b|\$)',
  ).firstMatch(combinators);
  if (clause == null) return null;
  return {
    for (final name in (clause.group(1) ?? '').split(','))
      if (name.trim().isNotEmpty) name.trim(),
  };
}

String _catalogueSource(Directory lib) {
  final buffer = StringBuffer();
  final files = lib
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
  for (final file in files) {
    buffer.writeln(_stripComments(file.readAsStringSync()));
  }
  return buffer.toString();
}

/// [source] without `//` comments and (nested) `/* */` blocks; string
/// literals are kept, so `//` inside a string is not a comment.
String _stripComments(String source) {
  final out = StringBuffer();
  var index = 0;
  while (index < source.length) {
    if (source.startsWith('//', index)) {
      while (index < source.length && source[index] != '\n') {
        index++;
      }
      continue;
    }
    if (source.startsWith('/*', index)) {
      var depth = 0;
      while (index < source.length) {
        if (source.startsWith('/*', index)) {
          depth++;
          index += 2;
        } else if (source.startsWith('*/', index)) {
          depth--;
          index += 2;
          if (depth == 0) break;
        } else {
          index++;
        }
      }
      out.write(' ');
      continue;
    }
    final char = source[index];
    if (char == "'" || char == '"') {
      final raw = index > 0 && source[index - 1] == 'r';
      final quote = source.startsWith(char * 3, index) ? char * 3 : char;
      final start = index;
      index += quote.length;
      while (index < source.length && !source.startsWith(quote, index)) {
        if (quote.length == 1 && source[index] == '\n') break;
        index += !raw && source[index] == r'\' ? 2 : 1;
      }
      index += quote.length;
      if (index > source.length) index = source.length;
      out.write(source.substring(start, index));
      continue;
    }
    out.write(char);
    index++;
  }
  return out.toString();
}
