import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

Future<void> main(List<String> arguments) async {
  final repositoryRoot = _findRepositoryRoot();
  final baseRevision = await _baseRevision(repositoryRoot, arguments);
  final changedFiles = await _changedFiles(repositoryRoot, baseRevision);
  final brandFile = _brandFile(repositoryRoot, arguments);
  final packagePaths = testPackagePathsForChangedFiles(
    repositoryRoot,
    changedFiles,
  );

  if (packagePaths.isEmpty) {
    stdout.writeln('No changed packages with tests.');
    return;
  }

  stdout
    ..writeln('Changed packages with tests:')
    ..writeln(packagePaths.map((path) => '- $path').join('\n'));

  for (final packagePath in packagePaths) {
    final packageDirectory = Directory.fromUri(
      repositoryRoot.uri.resolve('$packagePath/'),
    );
    final pubspec = loadYaml(
      File.fromUri(
        packageDirectory.uri.resolve('pubspec.yaml'),
      ).readAsStringSync(),
    );
    final isFlutterPackage = pubspec is YamlMap && usesFlutterTest(pubspec);

    stdout.writeln('\n==> $packagePath');
    if (isFlutterPackage) {
      await _run(
        'flutter',
        ['test', '--dart-define-from-file=${brandFile.path}'],
        workingDirectory: packageDirectory.path,
      );
    } else {
      if (packagePath != rootTestPackage) {
        await _run(
          'dart',
          const ['pub', 'get'],
          workingDirectory: packageDirectory.path,
        );
      }
      await _run(
        'dart',
        const ['test'],
        workingDirectory: packageDirectory.path,
      );
    }
  }

  stdout.writeln('\nAll changed-package tests passed.');
}

/// Whether `flutter test` runs the package: it depends on Flutter, or only its
/// tests do (the `brand` package lists `flutter_test` as a dev dependency).
bool usesFlutterTest(YamlMap pubspec) {
  for (final section in const ['dependencies', 'dev_dependencies']) {
    final dependencies = pubspec[section];
    if (dependencies is YamlMap &&
        (dependencies.containsKey('flutter') ||
            dependencies.containsKey('flutter_test'))) {
      return true;
    }
  }
  return false;
}

/// The workspace root itself, returned when `tool/**` or `test/**`
/// changes (its tests live in the root `test/`).
const rootTestPackage = '.';

/// Root-level files and folders the root tests cover.
const _rootTestFiles = {
  '.fvmrc',
  'Makefile',
  'analysis_options.yaml',
  'architecture.yaml',
  'pubspec.yaml',
};

/// Packages the module generator builds a module on; the root tests make a
/// module on a copy of them and check it.
const _generatorBase = {
  'modules/core',
  'modules/design_system',
  'modules/shared',
  'packages/project_lints',
};

/// Whether the root tests (`test/`) run for a change to [segments].
bool _affectsRootTests(List<String> segments) {
  if (segments.length == 1) return _rootTestFiles.contains(segments.first);
  if (const {'tool', 'test'}.contains(segments.first)) return true;
  if (segments.length < 2) return false;
  return _generatorBase.contains('${segments[0]}/${segments[1]}') ||
      (segments[0] == 'config' && segments[1] == 'brand');
}

/// Changes in these packages also run the Widgetbook tests, which hold the
/// catalogue coverage test of their public widgets.
const _catalogueSources = {'modules/design_system', 'modules/shared'};
const _cataloguePackage = 'apps/widgetbook';

List<String> testPackagePathsForChangedFiles(
  Directory repositoryRoot,
  Iterable<String> changedFiles,
) {
  final packagePaths = <String>{};

  bool hasTests(String packagePath) {
    final packageDirectory = Directory.fromUri(
      repositoryRoot.uri.resolve('$packagePath/'),
    );
    return File.fromUri(
          packageDirectory.uri.resolve('pubspec.yaml'),
        ).existsSync() &&
        Directory.fromUri(packageDirectory.uri.resolve('test/')).existsSync();
  }

  for (final changedFile in changedFiles) {
    final segments = changedFile.replaceAll(r'\', '/').split('/');
    if (_affectsRootTests(segments)) {
      if (hasTests(rootTestPackage)) packagePaths.add(rootTestPackage);
      if (segments.length == 1 ||
          const {'tool', 'test'}.contains(segments.first)) {
        continue;
      }
    }
    final isBrandPackage =
        segments.length >= 3 &&
        segments[0] == 'config' &&
        segments[1] == 'brand';
    if (!isBrandPackage &&
        (segments.length < 3 ||
            !const {'apps', 'modules', 'packages'}.contains(segments.first))) {
      continue;
    }

    final packagePath = '${segments[0]}/${segments[1]}';
    if (hasTests(packagePath)) packagePaths.add(packagePath);
    if (_catalogueSources.contains(packagePath) &&
        hasTests(_cataloguePackage)) {
      packagePaths.add(_cataloguePackage);
    }
  }

  // A change reaches every package that builds on the changed one, and a
  // golden image shows it: run each package with goldens that depends,
  // directly or through other packages, on a changed package. The other
  // dependants stay out, which keeps the run within the workflow's limit.
  final changedPackages = {
    for (final path in packagePaths)
      if (path != rootTestPackage) path,
  };
  if (changedPackages.isNotEmpty) {
    packagePaths.addAll(
      goldenPackagesDependingOn(repositoryRoot, changedPackages),
    );
  }

  return packagePaths.toList()..sort();
}

/// The packages with a `goldens` folder under `test/` that depend, directly
/// or through other workspace packages, on one of [changedPackages] (paths
/// such as `modules/design_system`).
List<String> goldenPackagesDependingOn(
  Directory repositoryRoot,
  Set<String> changedPackages,
) {
  final namesByPath = <String, String>{};
  final dependenciesByPath = <String, Set<String>>{};
  for (final root in const ['apps', 'modules', 'packages', 'config']) {
    final parent = Directory.fromUri(repositoryRoot.uri.resolve('$root/'));
    if (!parent.existsSync()) continue;
    for (final directory in parent.listSync().whereType<Directory>()) {
      final path = '$root/${directory.uri.pathSegments.reversed.skip(1).first}';
      final pubspecFile = File.fromUri(directory.uri.resolve('pubspec.yaml'));
      if (!pubspecFile.existsSync()) continue;
      final pubspec = loadYaml(pubspecFile.readAsStringSync());
      if (pubspec is! YamlMap || pubspec['name'] is! String) continue;
      namesByPath[path] = pubspec['name'] as String;
      dependenciesByPath[path] = {
        for (final section in const ['dependencies', 'dev_dependencies'])
          if (pubspec[section] is YamlMap)
            ...(pubspec[section] as YamlMap).keys.cast<String>(),
      };
    }
  }

  final affectedNames = {
    for (final path in changedPackages) ?namesByPath[path],
  };
  var grew = true;
  while (grew) {
    grew = false;
    for (final entry in namesByPath.entries) {
      final dependencies = dependenciesByPath[entry.key] ?? const <String>{};
      if (!affectedNames.contains(entry.value) &&
          dependencies.any(affectedNames.contains)) {
        affectedNames.add(entry.value);
        grew = true;
      }
    }
  }

  bool hasGoldens(String path) {
    final tests = Directory.fromUri(repositoryRoot.uri.resolve('$path/test/'));
    return tests.existsSync() &&
        tests
            .listSync(recursive: true)
            .whereType<Directory>()
            .any(
              (directory) =>
                  directory.uri.pathSegments
                      .where((segment) => segment.isNotEmpty)
                      .last ==
                  'goldens',
            );
  }

  return [
    for (final entry in namesByPath.entries)
      if (affectedNames.contains(entry.value) &&
          !changedPackages.contains(entry.key) &&
          hasGoldens(entry.key))
        entry.key,
  ]..sort();
}

/// Every test run passes the brand values (`BrandConfig` reads them as
/// defines). `--brand-file <path>` picks another file, for example the dummy
/// brand of `test/fixtures/brand/`; the default is the production brand.
File _brandFile(Directory repositoryRoot, List<String> arguments) {
  final index = arguments.indexOf('--brand-file');
  if (index != -1 && index + 1 >= arguments.length) {
    _usageError('Missing value after --brand-file.');
  }
  final path = index == -1
      ? 'config/brand/brand.production.json'
      : arguments[index + 1];
  final file = File.fromUri(repositoryRoot.uri.resolve(path));
  if (!file.existsSync()) _usageError('Brand file not found: $path');
  return file;
}

Future<String> _baseRevision(
  Directory repositoryRoot,
  List<String> arguments,
) async {
  String? configuredBase;
  for (var index = 0; index < arguments.length; index++) {
    if (arguments[index] != '--base') continue;
    if (index + 1 >= arguments.length) {
      _usageError('Missing value after --base.');
    }
    configuredBase = arguments[index + 1].trim();
    index++;
  }

  if (configuredBase != null &&
      configuredBase.isNotEmpty &&
      !RegExp(r'^0+$').hasMatch(configuredBase)) {
    return configuredBase;
  }

  final result = await Process.run(
    'git',
    const ['rev-parse', 'HEAD^'],
    workingDirectory: repositoryRoot.path,
  );
  if (result.exitCode != 0) {
    stderr.write(result.stderr);
    _usageError('Could not determine a base revision.');
  }
  return (result.stdout as String).trim();
}

Future<List<String>> _changedFiles(
  Directory repositoryRoot,
  String baseRevision,
) async {
  final result = await Process.run(
    'git',
    [
      'diff',
      '--name-only',
      '--diff-filter=ACMRT',
      '-z',
      '$baseRevision...HEAD',
    ],
    workingDirectory: repositoryRoot.path,
    stdoutEncoding: utf8,
  );
  if (result.exitCode != 0) {
    stderr.write(result.stderr);
    exit(result.exitCode);
  }

  return (result.stdout as String)
      .split('\u0000')
      .where((path) => path.isNotEmpty)
      .toList();
}

Future<void> _run(
  String executable,
  List<String> arguments, {
  required String workingDirectory,
}) async {
  final process = await Process.start(
    executable,
    arguments,
    workingDirectory: workingDirectory,
    mode: ProcessStartMode.inheritStdio,
  );
  final result = await process.exitCode;
  if (result != 0) exit(result);
}

Directory _findRepositoryRoot() {
  var current = Directory.current.absolute;
  while (true) {
    final pubspec = File.fromUri(current.uri.resolve('pubspec.yaml'));
    final modules = Directory.fromUri(current.uri.resolve('modules/'));
    if (pubspec.existsSync() && modules.existsSync()) return current;

    final parent = current.parent;
    if (parent.path == current.path) {
      _usageError('Could not find the repository root.');
    }
    current = parent;
  }
}

Never _usageError(String message) {
  stderr
    ..writeln(message)
    ..writeln(
      'Usage: dart run tool/validation/run_changed_tests.dart '
      '[--base <git-revision>] [--brand-file <path>]',
    );
  exit(64);
}
