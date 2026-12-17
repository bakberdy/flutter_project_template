import 'dart:io';

import 'package:yaml/yaml.dart';

/// Fails when a `lib/` file of a workspace package holds a visual literal, a
/// direct theme lookup outside the design system's token and theme files, or
/// a retired design-system name.
///
/// Run from the workspace root (or below it):
/// `dart run tool/validation/check_design_tokens.dart`. With no option it
/// scans the `lib/` of every workspace package. `--root <package>`
/// (repeatable, workspace-relative) scans only those packages;
/// `--dependencies-of <package>` (repeatable) scans that package and every
/// workspace package it depends on, directly or not.
///
/// Comments are ignored. A line is exempt when it holds the marker
/// `design-tokens: allow`, or when the line before it is a comment-only line
/// holding the marker. Skipped as generated: everything
/// under `lib/gen/` (assets, fonts and the gen-l10n output) and files ending
/// in `.g.dart`, `.gr.dart`, `.gen.dart`, `.freezed.dart`, `.config.dart` or
/// `.mocks.dart`.
///
/// Exit codes: 0 clean, 1 violations, 2 usage error (bad argument, no
/// workspace, a root that is not a workspace package or has no `lib/`, or
/// nothing to scan).
void main(List<String> arguments) {
  exitCode = runDesignTokenCli(
    arguments,
    current: Directory.current,
    out: stdout,
    err: stderr,
  );
}

const designTokenUsage =
    'Usage: dart run tool/validation/check_design_tokens.dart '
    '[--root <workspace-package>]... '
    '[--dependencies-of <workspace-package>]...';

const designTokenAllowMarker = 'design-tokens: allow';

/// Parses [arguments], finds the workspace above [current] and runs the
/// check. Returns the process exit code.
int runDesignTokenCli(
  List<String> arguments, {
  required Directory current,
  required StringSink out,
  required StringSink err,
}) {
  final DesignTokenOptions options;
  try {
    options = parseDesignTokenArguments(arguments);
  } on FormatException catch (error) {
    err
      ..writeln(error.message)
      ..writeln(designTokenUsage);
    return 2;
  }

  final workspace = findWorkspaceRoot(current);
  if (workspace == null) {
    err.writeln('Could not find the workspace root from ${current.path}.');
    return 2;
  }

  final List<String>? roots;
  try {
    roots = options.isEmpty
        ? null
        : {
            ...options.roots,
            for (final package in options.dependenciesOf)
              ...workspaceDependencyClosure(workspace, package),
          }.toList();
  } on FormatException catch (error) {
    err
      ..writeln(error.message)
      ..writeln(designTokenUsage);
    return 2;
  }

  return runDesignTokenCheck(workspace, roots: roots, out: out, err: err);
}

/// The parsed command line: explicit roots and packages whose workspace
/// dependencies are scanned, both normalised and de-duplicated.
final class DesignTokenOptions {
  const DesignTokenOptions(this.roots, this.dependenciesOf);

  final List<String> roots;
  final List<String> dependenciesOf;

  bool get isEmpty => roots.isEmpty && dependenciesOf.isEmpty;
}

/// Throws a [FormatException] for an unknown argument, a missing value or a
/// path that is not workspace-relative.
DesignTokenOptions parseDesignTokenArguments(List<String> arguments) {
  final roots = <String>{};
  final dependenciesOf = <String>{};
  for (var index = 0; index < arguments.length; index++) {
    final argument = arguments[index];
    final target = switch (argument) {
      '--root' => roots,
      '--dependencies-of' => dependenciesOf,
      _ => throw FormatException('Unknown argument: $argument'),
    };
    if (index + 1 >= arguments.length) {
      throw FormatException('Missing path after $argument.');
    }
    target.add(normalizeWorkspacePath(arguments[++index]));
  }
  return DesignTokenOptions(roots.toList(), dependenciesOf.toList());
}

/// `./apps/x/` → `apps/x`. Throws a [FormatException] for an empty or
/// absolute path, `.`, or any `..` segment.
String normalizeWorkspacePath(String raw) {
  final path = raw.trim().replaceAll(r'\', '/');
  if (path.startsWith('/') || RegExp('^[A-Za-z]:').hasMatch(path)) {
    throw FormatException('Root must be a workspace-relative path: $raw');
  }
  final segments = path
      .split('/')
      .where((segment) => segment.isNotEmpty && segment != '.')
      .toList();
  if (segments.isEmpty || segments.contains('..')) {
    throw FormatException('Root must be a workspace package path: $raw');
  }
  return segments.join('/');
}

/// The nearest directory at or above [start] whose `pubspec.yaml` declares
/// `workspace:` and that has a `modules/` directory.
Directory? findWorkspaceRoot(Directory start) {
  var current = start.absolute;
  while (true) {
    final pubspec = File.fromUri(current.uri.resolve('pubspec.yaml'));
    final modules = Directory.fromUri(current.uri.resolve('modules/'));
    if (pubspec.existsSync() &&
        modules.existsSync() &&
        RegExp(
          '^workspace:',
          multiLine: true,
        ).hasMatch(pubspec.readAsStringSync())) {
      return current;
    }
    final parent = current.parent;
    if (parent.path == current.path) return null;
    current = parent;
  }
}

/// Workspace members of the root `pubspec.yaml` (normalised paths) mapped to
/// their package names.
Map<String, String> workspacePackages(Directory workspace) {
  final root = loadYaml(
    File.fromUri(workspace.uri.resolve('pubspec.yaml')).readAsStringSync(),
  );
  final members = root is YamlMap ? root['workspace'] : null;
  final packages = <String, String>{};
  if (members is! YamlList) return packages;
  for (final member in members) {
    final path = normalizeWorkspacePath('$member');
    final pubspec = File.fromUri(workspace.uri.resolve('$path/pubspec.yaml'));
    if (!pubspec.existsSync()) continue;
    final yaml = loadYaml(pubspec.readAsStringSync());
    final name = yaml is YamlMap ? yaml['name'] : null;
    if (name is String) packages[path] = name;
  }
  return packages;
}

/// [package] and every workspace package reachable through its
/// `dependencies` (not `dev_dependencies`), sorted.
///
/// Throws a [FormatException] when [package] is not a workspace member.
List<String> workspaceDependencyClosure(Directory workspace, String package) {
  final packages = workspacePackages(workspace);
  if (!packages.containsKey(package)) {
    throw FormatException('Not a workspace package: $package');
  }
  final pathByName = {
    for (final MapEntry(key: path, value: name) in packages.entries) name: path,
  };
  final result = <String>{};
  final pending = [package];
  while (pending.isNotEmpty) {
    final path = pending.removeLast();
    if (!result.add(path)) continue;
    final yaml = loadYaml(
      File.fromUri(
        workspace.uri.resolve('$path/pubspec.yaml'),
      ).readAsStringSync(),
    );
    final dependencies = yaml is YamlMap ? yaml['dependencies'] : null;
    if (dependencies is! YamlMap) continue;
    for (final name in dependencies.keys) {
      final dependency = pathByName[name];
      if (dependency != null) pending.add(dependency);
    }
  }
  return result.toList()..sort();
}

/// A forbidden pattern and the workspace-relative path prefixes where it is
/// allowed.
final class DesignTokenRule {
  const DesignTokenRule(this.label, this.pattern, this.allowedIn);

  final String label;
  final Pattern pattern;
  final List<String> allowedIn;

  bool allows(String relativePath) => allowedIn.any(relativePath.startsWith);
}

final class DesignTokenViolation {
  const DesignTokenViolation(this.path, this.line, this.label);

  /// Path relative to the workspace root, with forward slashes.
  final String path;
  final int line;
  final String label;

  @override
  String toString() => '$path:$line: $label';
}

const _designSystemLib = 'modules/design_system/lib/';
const _tokens = '${_designSystemLib}src/foundation/tokens/';
const _theme = '${_designSystemLib}src/foundation/theme/';
const _accessors =
    '${_designSystemLib}src/foundation/extensions/build_context_ds_x.dart';

final designTokenRules = <DesignTokenRule>[
  // A literal argument: hex (`0x…`, `0X…`) or decimal.
  DesignTokenRule('Color(literal', RegExp(r'\bColor\(\s*\d'), const [_tokens]),
  DesignTokenRule('Color.from', RegExp(r'\bColor\.from\w*\('), const [_tokens]),
  DesignTokenRule('Colors.', RegExp(r'\bColors\.'), const [_tokens, _theme]),
  DesignTokenRule(
    'Theme.of(',
    RegExp(r'\bTheme\.of\('),
    const [_theme, _accessors],
  ),
  DesignTokenRule(
    'Theme.maybeOf(',
    RegExp(r'\bTheme\.maybeOf\('),
    const [_theme, _accessors],
  ),
  // Material icons: use `DsIcons` (not `DsIcons.`, `CupertinoIcons.`).
  DesignTokenRule('Icons.', RegExp(r'(?<![A-Za-z0-9_])Icons\.'), const []),
  DesignTokenRule('fromSeed', RegExp(r'\bfromSeed\b'), const []),
  DesignTokenRule(
    'retired design-system name',
    RegExp(
      r'\b(?:DesignSpacingTokens|DesignRadiusTokens|designColors|'
      r'designTextTheme)\b',
    ),
    const [],
  ),
];

/// The workspace members that have a `lib/` directory, sorted.
List<String> defaultDesignTokenRoots(Directory workspace) => [
  for (final path in workspacePackages(workspace).keys)
    if (Directory.fromUri(workspace.uri.resolve('$path/lib/')).existsSync())
      path,
]..sort();

/// [source] with `//` comments and (nested) `/* */` blocks replaced by
/// spaces, split into lines; line numbers are kept. String literals are left
/// as they are, so a `//` inside a string does not start a comment.
List<String> stripDartComments(String source) {
  final out = StringBuffer();
  var index = 0;
  while (index < source.length) {
    final char = source[index];
    final next = index + 1 < source.length ? source[index + 1] : '';

    if (char == '/' && next == '/') {
      while (index < source.length && source[index] != '\n') {
        out.write(' ');
        index++;
      }
      continue;
    }
    if (char == '/' && next == '*') {
      var depth = 0;
      while (index < source.length) {
        if (source.startsWith('/*', index)) {
          depth++;
          out.write('  ');
          index += 2;
        } else if (source.startsWith('*/', index)) {
          depth--;
          out.write('  ');
          index += 2;
          if (depth == 0) break;
        } else {
          out.write(source[index] == '\n' ? '\n' : ' ');
          index++;
        }
      }
      continue;
    }
    if (char == "'" || char == '"') {
      final raw = index > 0 && source[index - 1] == 'r';
      final quote = source.startsWith(char * 3, index) ? char * 3 : char;
      out.write(quote);
      index += quote.length;
      while (index < source.length && !source.startsWith(quote, index)) {
        if (!raw && source[index] == r'\' && index + 1 < source.length) {
          out.write(source.substring(index, index + 2));
          index += 2;
          continue;
        }
        if (quote.length == 1 && source[index] == '\n') break;
        out.write(source[index]);
        index++;
      }
      if (source.startsWith(quote, index)) {
        out.write(quote);
        index += quote.length;
      }
      continue;
    }
    out.write(char);
    index++;
  }
  return out.toString().split('\n');
}

/// Scans `<root>/lib/` of each workspace-relative package [roots]; returns
/// the violations and the number of files scanned.
({List<DesignTokenViolation> violations, int files}) scanDesignTokens(
  Directory workspace,
  List<String> roots,
) {
  final workspacePath = workspace.absolute.uri.path;
  final violations = <DesignTokenViolation>[];
  var scannedFiles = 0;

  for (final root in roots) {
    final lib = Directory.fromUri(workspace.absolute.uri.resolve('$root/lib/'));
    if (!lib.existsSync()) continue;
    final libPath = lib.uri.path;

    final files =
        lib
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      final filePath = file.absolute.uri.path;
      if (isGeneratedDartFile(filePath.substring(libPath.length))) continue;
      scannedFiles++;
      final relativePath = filePath.substring(workspacePath.length);

      final source = file.readAsStringSync();
      final original = source.split('\n');
      final code = stripDartComments(source);
      for (var index = 0; index < code.length; index++) {
        // The marker exempts its own line, or the next line when it stands
        // on a comment-only line.
        if (original[index].contains(designTokenAllowMarker) ||
            (index > 0 &&
                code[index - 1].trim().isEmpty &&
                original[index - 1].contains(designTokenAllowMarker))) {
          continue;
        }
        for (final rule in designTokenRules) {
          if (rule.allows(relativePath)) continue;
          if (rule.pattern.allMatches(code[index]).isEmpty) continue;
          violations.add(
            DesignTokenViolation(relativePath, index + 1, rule.label),
          );
        }
      }
    }
  }
  return (violations: violations, files: scannedFiles);
}

/// Prints the result and returns the process exit code: 0 when clean, 1 on
/// violations, 2 when a root is not a workspace package, has no `lib/`, or
/// nothing is scanned.
///
/// [roots] are workspace-relative package paths; null scans every package
/// of [defaultDesignTokenRoots].
int runDesignTokenCheck(
  Directory workspace, {
  required StringSink out,
  required StringSink err,
  List<String>? roots,
}) {
  final packages = workspacePackages(workspace);
  final scanned = roots == null
      ? defaultDesignTokenRoots(workspace)
      : roots.toSet().toList();
  for (final root in scanned) {
    if (!packages.containsKey(root)) {
      err.writeln('Not a workspace package: $root');
      return 2;
    }
    final lib = Directory.fromUri(workspace.absolute.uri.resolve('$root/lib/'));
    if (!lib.existsSync()) {
      err.writeln('Package lib/ not found: $root/lib');
      return 2;
    }
  }

  final result = scanDesignTokens(workspace, scanned);
  if (result.files == 0) {
    err.writeln('Nothing to scan: no Dart files in ${scanned.join(', ')}.');
    return 2;
  }
  if (result.violations.isEmpty) {
    out.writeln(
      'No design token violations found '
      '(${result.files} files in ${scanned.length} packages).',
    );
    return 0;
  }

  err.writeln('Design token violations found:');
  result.violations.forEach(err.writeln);
  err.writeln(
    'Read colors and text styles through context.ds* and put visual '
    'values in modules/design_system/lib/src/foundation/tokens; mark a '
    'deliberate exception with "// $designTokenAllowMarker" and a reason.',
  );
  return 1;
}

bool isGeneratedDartFile(String libRelativePath) =>
    libRelativePath.startsWith('gen/') ||
    RegExp(
      r'\.(?:g|gr|gen|freezed|config|mocks)\.dart$',
    ).hasMatch(libRelativePath);
