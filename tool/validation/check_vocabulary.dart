import 'dart:io';

const _usage = '''
Find the names that the repository vocabulary does not have.

The vocabulary is: entity, failure, repository, data source, model, use case,
Bloc (with events and state), screen, widget, scope, DI module, route and path
class. This check reports a folder under a package's lib/ named contracts,
coordinators, gateways, storage, readers or services, and a class whose name
ends in Coordinator, Contract, Holder, Service, Store, Gate, Hook, Hooks,
Tracker, Registry, Reader, Writer, Resolver or Gateway.

It scans apps/, modules/ (not core or design_system, whose internals are out of
scope) and config/brand, skips generated files, and by default only reports.

Usage:
  dart run tool/validation/check_vocabulary.dart [options]

Options:
  --strict       Exit 1 when anything is found. Without it the check prints
                 the findings and exits 0.
  --root <path>  Repository root. Defaults to the current directory.
  -h, --help     Show this help.
''';

/// Folder names that no package holds under `lib/`.
const forbiddenFolders = {
  'contracts',
  'coordinators',
  'gateways',
  'storage',
  'readers',
  'services',
};

/// Class-name suffixes that name a concept the vocabulary does not have.
const forbiddenSuffixes = [
  'Coordinator',
  'Contract',
  'Holder',
  'Service',
  'Store',
  'Gate',
  'Hooks',
  'Hook',
  'Tracker',
  'Registry',
  'Reader',
  'Writer',
  'Resolver',
  'Gateway',
];

/// Names that end in a forbidden suffix but are something else (the
/// specification's "out of scope" list).
const allowedClassNames = {
  'AppVersionGate',
  'SupportedLocaleResolver',
  'ClientRootRouteResolver',
};

const _advice =
    'Use a repository, data source, use case, Bloc, widget or callback '
    'instead (AGENTS.md, "Layers").';

/// Packages whose internals the check leaves alone.
const _skippedPackages = {'modules/core', 'modules/design_system'};

final _classDeclaration = RegExp(
  r'^\s*(?:(?:abstract|base|final|interface|sealed|mixin)\s+)*'
  r'(?:class|mixin)\s+([A-Z]\w*)',
  multiLine: true,
);

/// Returns one line per forbidden folder or class name under the `lib/`
/// folders of the repository at [root], sorted.
List<String> vocabularyViolations(Directory root) {
  final violations = <String>[];
  for (final lib in _libraries(root)) {
    _scan(root, lib, violations);
  }
  return violations..sort();
}

List<Directory> _libraries(Directory root) {
  final libraries = <Directory>[];
  for (final top in ['apps', 'modules', 'config']) {
    final directory = Directory('${root.path}/$top');
    if (!directory.existsSync()) continue;
    for (final package in directory.listSync().whereType<Directory>()) {
      final relative = _relative(root, package);
      if (_skippedPackages.contains(relative)) continue;
      final lib = Directory('${package.path}/lib');
      if (lib.existsSync()) libraries.add(lib);
    }
  }
  return libraries;
}

void _scan(Directory root, Directory lib, List<String> violations) {
  for (final entity in lib.listSync(recursive: true, followLinks: false)) {
    final path = _relative(root, entity);
    final segments = path.split('/');
    final libIndex = segments.indexOf('lib');
    final below = segments.sublist(libIndex + 1);
    if (entity is Directory) {
      if (forbiddenFolders.contains(below.last)) {
        violations.add(
          '$path: folder "${below.last}" is not in the vocabulary',
        );
      }
    } else if (entity is File && path.endsWith('.dart')) {
      if (below.first == 'gen' || _isGenerated(path)) continue;
      final source = entity.readAsStringSync();
      for (final match in _classDeclaration.allMatches(source)) {
        final name = match.group(1);
        if (name == null || allowedClassNames.contains(name)) continue;
        final suffix = forbiddenSuffixes.where(name.endsWith).firstOrNull;
        if (suffix != null && name != suffix) {
          violations.add('$path: class "$name" ends in "$suffix"');
        }
      }
    }
  }
}

bool _isGenerated(String path) =>
    RegExp(r'\.(g|freezed|gr|module|config)\.dart$').hasMatch(path);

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

  final violations = vocabularyViolations(root);
  if (violations.isEmpty) {
    stdout.writeln('Every folder and class name is in the vocabulary.');
    return;
  }
  final report = [
    'Names outside the vocabulary (${violations.length}):',
    ...violations.map((violation) => '  $violation'),
    _advice,
    if (!strict) 'Report only: pass --strict to fail on these.',
  ].join('\n');
  if (strict) {
    stderr.writeln(report);
    exitCode = 1;
  } else {
    stdout.writeln(report);
  }
}
