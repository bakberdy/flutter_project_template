import 'dart:io';

const _usage = '''
List the Blocs that are provided somewhere a Bloc may not be.

A Bloc serves one screen or one self-contained widget. It is created by a
`BlocProvider(create: ...)` in a screen, a widget under presentation/widgets or
presentation/screens, or the tab route of a module. The only Blocs provided
above the app are NavigationBloc, UserBloc, SessionBloc, ThemeBloc,
LocaleBloc, MaintenanceBloc, AppUpdateBloc and NotificationBadgeBloc, each
created once by the scope that owns it (a *_scope.dart file or the app).
`BlocProvider.value` hands an existing Bloc to a sheet and is allowed there; in
a scope or the app it is held to the same list when the call names the Bloc.

The check reads the source text, so it lists candidates; it scans apps/ and
modules/ (not test/), and by default only reports.

Usage:
  dart run tool/validation/check_bloc_providers.dart [options]

Options:
  --strict       Exit 1 when anything is found. Without it the check prints
                 the findings and exits 0.
  --root <path>  Repository root. Defaults to the current directory.
  -h, --help     Show this help.
''';

/// The Blocs a scope provides above the app.
const appLevelBlocs = {
  'NavigationBloc',
  'UserBloc',
  'SessionBloc',
  'ThemeBloc',
  'LocaleBloc',
  'MaintenanceBloc',
  'AppUpdateBloc',
  'NotificationBadgeBloc',
};

final _provider = RegExp(
  r'\bBlocProvider\s*(<\s*(\w+)\s*>)?\s*(\.\s*value)?\s*\(',
);
final _blocName = RegExp(r'\b([A-Z]\w*Bloc)\b');

/// Returns one line per `BlocProvider(create: ...)` that provides a Bloc
/// where it may not, over the Dart sources of the repository at [root], sorted.
List<String> blocProviderViolations(Directory root) {
  final violations = <String>[];
  for (final top in ['apps', 'modules']) {
    final directory = Directory('${root.path}/$top');
    if (!directory.existsSync()) continue;
    for (final entity in directory.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = _relative(root, entity);
      if (!path.contains('/lib/') || _isGenerated(path)) continue;
      final source = _withoutComments(entity.readAsStringSync());
      for (final match in _provider.allMatches(source)) {
        final call = _callText(source, match.end - 1);
        final isValue = match.group(3) != null;
        if (!isValue && !call.contains(RegExp(r'\bcreate\s*:'))) continue;
        final bloc = match.group(2) ?? _blocName.firstMatch(call)?.group(1);
        // A sheet may hand its screen's Bloc on; only a scope or the app is
        // held to the list, and only when the call names the Bloc.
        if (isValue && bloc == null) continue;
        final reason = isValue ? _valueReason(path, bloc) : _reason(path, bloc);
        if (reason != null) {
          violations.add('$path: ${bloc ?? 'a Bloc'} $reason');
        }
      }
    }
  }
  return violations..sort();
}

String? _valueReason(String path, String? bloc) {
  final isScope = path.startsWith('apps/') || path.endsWith('_scope.dart');
  if (!isScope || appLevelBlocs.contains(bloc)) return null;
  return 'is provided by a scope or the app but is not one of '
      '${appLevelBlocs.join(', ')}';
}

String? _reason(String path, String? bloc) {
  final isScope = path.startsWith('apps/') || path.endsWith('_scope.dart');
  if (isScope) {
    return appLevelBlocs.contains(bloc)
        ? null
        : 'is provided by a scope or the app but is not one of '
              '${appLevelBlocs.join(', ')}';
  }
  if (appLevelBlocs.contains(bloc)) {
    return 'is an app-level Bloc and must be created by its scope';
  }
  final name = path.split('/').last;
  final isScreenOrWidget =
      name.endsWith('_screen.dart') ||
      path.contains('/presentation/screens/') ||
      path.contains('/presentation/widgets/');
  final isTabRoute = name.contains('_tab');
  if (isScreenOrWidget || isTabRoute) return null;
  return 'is provided outside a screen, a widget or a tab route';
}

/// The text of the call whose opening parenthesis is at [open].
String _callText(String source, int open) {
  var depth = 0;
  for (var i = open; i < source.length; i++) {
    final char = source[i];
    if (char == '(') depth++;
    if (char == ')' && --depth == 0) return source.substring(open, i + 1);
  }
  return source.substring(open);
}

String _withoutComments(String source) => source
    .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
    .replaceAll(RegExp('//.*'), '');

bool _isGenerated(String path) =>
    RegExp(r'\.(g|freezed|gr|module|config)\.dart$').hasMatch(path) ||
    path.contains('/lib/gen/');

String _relative(Directory root, FileSystemEntity entity) {
  final rootPath = root.absolute.path.replaceAll(RegExp(r'/+$'), '');
  return entity.absolute.path.substring(rootPath.length + 1);
}

void main(List<String> arguments) {
  if (arguments.contains('-h') || arguments.contains('--help')) {
    stdout.write(_usage);
    return;
  }
  var root = Directory.current;
  final rootIndex = arguments.indexOf('--root');
  if (rootIndex >= 0) {
    if (rootIndex + 1 >= arguments.length) {
      stderr.writeln('Missing path after --root.');
      exit(64);
    }
    root = Directory(arguments[rootIndex + 1]);
  }
  final strict = arguments.contains('--strict');

  final violations = blocProviderViolations(root);
  if (violations.isEmpty) {
    stdout.writeln('Every Bloc is provided where a Bloc may be.');
    return;
  }
  final report = [
    'Blocs provided in the wrong place (${violations.length}):',
    ...violations.map((violation) => '  $violation'),
    'See AGENTS.md, "Blocs".',
    if (!strict) 'Report only: pass --strict to fail on these.',
  ].join('\n');
  if (strict) {
    stderr.writeln(report);
    exitCode = 1;
  } else {
    stdout.writeln(report);
  }
}
