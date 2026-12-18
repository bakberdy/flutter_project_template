import 'dart:io';

const _usage = '''
Create a feature module using the repository architecture contract.

Usage:
  dart run tool/generation/create_feature_module.dart <module_name> [options]

Options:
  --feature <feature_name>  Initial feature directory. Defaults to module_name.
  --description <text>      Package description.
  --no-codegen              Skip pub get, generators, format, and analyze.
  --root <path>             Repository root. Defaults to auto-detection.
  -h, --help                Show this help.

Examples:
  dart run tool/generation/create_feature_module.dart client_orders
  dart run tool/generation/create_feature_module.dart example_reports --feature reports
''';

Future<void> main(List<String> arguments) async {
  final options = _parseArguments(arguments);
  if (options.showHelp) {
    stdout.write(_usage);
    return;
  }

  final moduleName = options.moduleName;
  if (moduleName == null) _usageError('module_name is required.');
  _validateName(moduleName, 'module_name');

  final featureName = options.featureName ?? moduleName;
  _validateName(featureName, 'feature_name');

  final repositoryRootPath = options.repositoryRoot;
  final repositoryRoot = repositoryRootPath == null
      ? _findRepositoryRoot()
      : _resolveRepositoryRoot(repositoryRootPath);
  _validateRepositoryRoot(repositoryRoot);

  final moduleDirectory = Directory.fromUri(
    repositoryRoot.uri.resolve('modules/$moduleName/'),
  );
  if (moduleDirectory.existsSync()) {
    stderr.writeln('Module already exists: ${moduleDirectory.path}');
    exit(1);
  }

  final moduleClass = _toPascalCase(moduleName);
  final assetGetter =
      '${moduleClass[0].toLowerCase()}${moduleClass.substring(1)}';
  final description = options.description ?? '$moduleClass feature module.';

  _createScaffold(
    moduleDirectory: moduleDirectory,
    moduleName: moduleName,
    moduleClass: moduleClass,
    featureName: featureName,
    assetGetter: assetGetter,
    description: description,
  );
  _createFeatureSlice(
    moduleDirectory: moduleDirectory,
    moduleName: moduleName,
    featureName: featureName,
  );
  _addWorkspaceEntry(repositoryRoot, moduleName);
  _addArchitectureEntry(repositoryRoot, moduleName);

  stdout
    ..writeln('Repository: ${repositoryRoot.path}')
    ..writeln('Created modules/$moduleName.');

  if (!options.runCodegen) {
    stdout.writeln('Code generation skipped (--no-codegen).');
    return;
  }

  await _run(repositoryRoot, 'flutter', ['pub', 'get']);
  await _run(moduleDirectory, 'flutter', ['gen-l10n']);
  await _run(
    moduleDirectory,
    'dart',
    ['run', 'build_runner', 'build'],
  );
  await _run(moduleDirectory, 'dart', ['format', 'lib', 'test']);
  await _run(moduleDirectory, 'flutter', ['analyze']);

  stdout.writeln('Module $moduleName is generated and validated.');
}

void _createScaffold({
  required Directory moduleDirectory,
  required String moduleName,
  required String moduleClass,
  required String featureName,
  required String assetGetter,
  required String description,
}) {
  final directories = [
    'assets/$moduleName/icons',
    'assets/$moduleName/images',
    'assets/$moduleName/files',
    'lib/l10n',
    'lib/src/common/config/di',
    'lib/src/features/$featureName/data',
    'lib/src/features/$featureName/domain',
    'lib/src/features/$featureName/presentation',
    'test/common/presentation/extensions',
    'test/features/$featureName',
  ];
  for (final path in directories) {
    Directory.fromUri(
      moduleDirectory.uri.resolve('$path/'),
    ).createSync(recursive: true);
  }

  _write(
    moduleDirectory,
    'README.md',
    '''
# $moduleName

$description

The package follows `docs/architecture/feature-module-structure.md`.
Localization and generated module assets are available internally through
`context.l10n` and `context.assets`. Internal context, assets, constants,
endpoints, and navigation paths must not be exported from the package barrel.
''',
  );
  _write(
    moduleDirectory,
    'pubspec.yaml',
    '''
name: $moduleName
description: $description
publish_to: none
version: 0.1.0
resolution: workspace

environment:
  sdk: ^3.14.0
  flutter: ">=3.50.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  core:
    path: ../core
  design_system:
    path: ../design_system
  shared:
    path: ../shared
  dartz: ^0.10.1
  equatable: ^3.0.0
  flutter_bloc: ^9.1.1
  freezed_annotation: ^3.1.0
  get_it: ^9.2.0
  injectable: ^3.0.0
  intl: ^0.20.2
  json_annotation: ^4.12.0

dev_dependencies:
  build_runner: ^2.13.0
  flutter_gen_runner: ^5.13.0+1
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  freezed: ^4.0.1
  injectable_generator: ^3.0.2
  json_serializable: ^6.13.0
  mocktail: ^1.0.5

flutter:
  generate: true
  assets:
    - assets/$moduleName/

flutter_gen:
  assets:
    outputs:
      package_parameter_enabled: true
''',
  );
  _write(
    moduleDirectory,
    'build.yaml',
    r'''
targets:
  $default:
    builders:
      source_gen:combining_builder:
        options:
          ignore_for_file:
            - unnecessary_null_checks
            - document_ignores

      json_serializable:
        options:
          field_rename: snake

      freezed:
        generate_for:
          - lib/src/features/**/domain/entities/**.dart
          - lib/src/features/**/presentation/blocs/**.dart
        options:
          to_json: false
          from_json: false
          when: false
          map: false

      injectable_generator:injectable_builder:
        options:
          auto_register: true
          generate_for_injectable: true

      flutter_gen_runner:
        options:
          output: lib/gen/
          line_length: 80
''',
  );
  _write(
    moduleDirectory,
    'l10n.yaml',
    '''
arb-dir: lib/l10n
template-arb-file: ${moduleName}_en.arb
output-dir: lib/gen/l10n
output-localization-file: ${moduleName}_localizations.dart
output-class: ${moduleClass}Localizations
nullable-getter: false
header: "// ignore_for_file: deprecated_member_use"
''',
  );
  _write(
    moduleDirectory,
    'lib/$moduleName.dart',
    '''
library;

export 'gen/l10n/${moduleName}_localizations.dart';
export 'src/common/config/di/${moduleName}_data_sources.dart';
export 'src/common/config/di/${moduleName}_di.dart';
export 'src/common/config/di/${moduleName}_di.module.dart';
''',
  );

  for (final locale in ['en', 'kk', 'ru']) {
    _write(
      moduleDirectory,
      'lib/l10n/${moduleName}_$locale.arb',
      '''
{
  "@@locale": "$locale"
}
''',
    );
  }

  _write(
    moduleDirectory,
    'lib/src/common/presentation/extensions/${moduleName}_context_x.dart',
    '''
import 'package:$moduleName/gen/assets.gen.dart';
import 'package:$moduleName/gen/l10n/${moduleName}_localizations.dart';
import 'package:flutter/widgets.dart';

extension ${moduleClass}ContextX on BuildContext {
  ${moduleClass}Localizations get l10n =>
      ${moduleClass}Localizations.of(this);

  \$Assets${moduleClass}Gen get assets => Assets.$assetGetter;
}
''',
  );
  _write(
    moduleDirectory,
    'lib/src/common/config/di/${moduleName}_di.dart',
    '''
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:$moduleName/src/common/config/di/${moduleName}_di.module.dart';

@InjectableInit.microPackage()
Future<void> configure${moduleClass}Dependencies() async =>
    ${moduleClass}PackageModule().init(GetItHelper(GetIt.instance));
''',
  );
  _write(
    moduleDirectory,
    'test/common/presentation/extensions/${moduleName}_context_x_test.dart',
    '''
import 'package:$moduleName/gen/assets.gen.dart';
import 'package:$moduleName/gen/l10n/${moduleName}_localizations.dart';
import 'package:$moduleName/src/common/presentation/extensions/${moduleName}_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ${moduleClass}Localizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<${moduleClass}Localizations>());
            expect(context.assets, same(Assets.$assetGetter));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
''',
  );

  final emptyFiles = [
    'assets/$moduleName/.gitkeep',
    'assets/$moduleName/icons/.gitkeep',
    'assets/$moduleName/images/.gitkeep',
    'assets/$moduleName/files/.gitkeep',
    'lib/src/features/$featureName/presentation/.gitkeep',
  ];
  for (final path in emptyFiles) {
    File.fromUri(moduleDirectory.uri.resolve(path)).createSync(recursive: true);
  }
}

/// The first vertical slice of the feature: a data source interface with a
/// sample implementation that answers from memory (marked `SampleDataSource`),
/// a repository that returns `Either`, and a use case. An app connects its
/// backend by registering its own implementation of the data source.
void _createFeatureSlice({
  required Directory moduleDirectory,
  required String moduleName,
  required String featureName,
}) {
  final feature = _toPascalCase(featureName);
  final base = 'lib/src/features/$featureName';
  final import = 'package:$moduleName/src/features/$featureName';

  _write(
    moduleDirectory,
    '$base/data/datasources/${featureName}_data_source.dart',
    '''
/// Reads the items of the $featureName feature from the server.
///
/// Write an implementation that calls your backend and register it in place of
/// the sample one.
abstract interface class ${feature}DataSource {
  Future<List<String>> loadItems();
}
''',
  );
  final listName =
      '${_toPascalCase(moduleName).substring(0, 1).toLowerCase()}'
      '${_toPascalCase(moduleName).substring(1)}RemoteDataSources';
  _write(
    moduleDirectory,
    'lib/src/common/config/di/${moduleName}_data_sources.dart',
    '''
import '$import/data/datasources/${featureName}_data_source.dart';

/// The data source interfaces of this module that have a sample behind them.
/// The app adds this list to `appRemoteDataSources` (`apps/client_app/lib/di/di.dart`),
/// so a production build refuses to start while one of them is still answered
/// by a `SampleDataSource`. Add every new data source interface here.
const $listName = <Type>[${feature}DataSource];
''',
  );
  _write(
    moduleDirectory,
    '$base/data/datasources/${featureName}_sample_data_source.dart',
    '''
import 'package:core/core.dart';
import '$import/data/datasources/${featureName}_data_source.dart';
import 'package:injectable/injectable.dart';

/// Answers from memory, so the app runs without a server.
@LazySingleton(as: ${feature}DataSource)
class ${feature}SampleDataSource
    implements ${feature}DataSource, SampleDataSource {
  @override
  Future<List<String>> loadItems() async => const ['First item', 'Second item'];
}
''',
  );
  _write(
    moduleDirectory,
    '$base/domain/repositories/${featureName}_repository.dart',
    '''
import 'package:core/core.dart';

abstract interface class ${feature}Repository {
  FutureEither<List<String>> getItems();
}
''',
  );
  _write(
    moduleDirectory,
    '$base/data/repositories/${featureName}_repository_impl.dart',
    '''
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import '$import/data/datasources/${featureName}_data_source.dart';
import '$import/domain/repositories/${featureName}_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ${feature}Repository)
class ${feature}RepositoryImpl implements ${feature}Repository {
  ${feature}RepositoryImpl(this._dataSource);

  final ${feature}DataSource _dataSource;

  @override
  FutureEither<List<String>> getItems() async {
    try {
      return Right(await _dataSource.loadItems());
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '\$runtimeType.getItems'));
    }
  }
}
''',
  );
  _write(
    moduleDirectory,
    '$base/domain/usecases/get_${featureName}_items_use_case.dart',
    '''
import 'package:core/core.dart';
import '$import/domain/repositories/${featureName}_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class Get${feature}ItemsUseCase extends UseCase<List<String>, NoParams> {
  Get${feature}ItemsUseCase(this._repository);

  final ${feature}Repository _repository;

  @override
  FutureEither<List<String>> call(NoParams params) => _repository.getItems();
}
''',
  );
  _write(
    moduleDirectory,
    'test/features/$featureName/data/${featureName}_repository_impl_test.dart',
    '''
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '$import/data/datasources/${featureName}_data_source.dart';
import '$import/data/datasources/${featureName}_sample_data_source.dart';
import '$import/data/repositories/${featureName}_repository_impl.dart';

class _MockDataSource extends Mock implements ${feature}DataSource {}

void main() {
  test('the sample data source is marked as sample data', () {
    expect(${feature}SampleDataSource(), isA<SampleDataSource>());
  });

  test('returns the items of the data source', () async {
    final repository = ${feature}RepositoryImpl(${feature}SampleDataSource());

    final result = await repository.getItems();

    expect(result.getOrElse(() => const []), ['First item', 'Second item']);
  });

  test('returns a failure when the data source throws', () async {
    final dataSource = _MockDataSource();
    when(dataSource.loadItems).thenThrow(Exception('offline'));

    final result = await ${feature}RepositoryImpl(dataSource).getItems();

    expect(result.isLeft(), isTrue);
  });
}
''',
  );
}

void _write(Directory root, String path, String contents) {
  final normalizedContents = contents.startsWith('\n')
      ? contents.substring(1)
      : contents;
  File.fromUri(root.uri.resolve(path))
    ..createSync(recursive: true)
    ..writeAsStringSync(
      path.endsWith('.dart')
          ? _sortImports(normalizedContents)
          : normalizedContents,
    );
}

/// Sorts the first block of consecutive `import` lines the way the
/// `directives_ordering` lint expects: `dart:` first, then the rest by URI.
String _sortImports(String source) {
  final lines = source.split('\n');
  final start = lines.indexWhere((line) => line.startsWith('import '));
  if (start < 0) return source;
  var end = start;
  while (end < lines.length && lines[end].startsWith('import ')) {
    end++;
  }
  final block = lines.sublist(start, end)
    ..sort((a, b) {
      final aDart = a.startsWith("import 'dart:");
      final bDart = b.startsWith("import 'dart:");
      if (aDart != bDart) return aDart ? -1 : 1;
      return a.compareTo(b);
    });
  return [
    ...lines.sublist(0, start),
    ...block,
    ...lines.sublist(end),
  ].join('\n');
}

/// Registers the module in `architecture.yaml`: in the `features` group and as
/// a module that may use `core`, `ui`, `shared` and `brand`.
void _addArchitectureEntry(Directory repositoryRoot, String moduleName) {
  final file = File.fromUri(repositoryRoot.uri.resolve('architecture.yaml'));
  if (!file.existsSync()) {
    stderr.writeln(
      'architecture.yaml was not found in ${repositoryRoot.path}.',
    );
    exit(1);
  }
  var source = file.readAsStringSync();
  final features = RegExp(
    r'^  features:\n(?:    - .*\n)*',
    multiLine: true,
  ).firstMatch(source);
  final rules = source.indexOf('\nrules:');
  if (features == null || rules < 0) {
    stderr.writeln('architecture.yaml has no features group or rules section.');
    exit(1);
  }
  final entry =
      '''
  $moduleName:
    path: modules/$moduleName
    allow:
      groups:
        - core
        - ui
        - shared
        - brand
''';
  source = source.replaceRange(rules + 1, rules + 1, '$entry\n');
  source = source.replaceRange(
    features.end,
    features.end,
    '    - $moduleName\n',
  );
  file.writeAsStringSync(source);
}

void _addWorkspaceEntry(Directory repositoryRoot, String moduleName) {
  final pubspec = File.fromUri(repositoryRoot.uri.resolve('pubspec.yaml'));
  final source = pubspec.readAsStringSync();
  final workspaceEntry = '  - modules/$moduleName';
  if (source.split('\n').contains(workspaceEntry)) return;

  final workspace = RegExp(
    r'^workspace:\n(?:[ \t]+.*\n)*',
    multiLine: true,
  ).firstMatch(source);
  if (workspace == null) {
    stderr.writeln('Root pubspec.yaml does not define a workspace.');
    exit(1);
  }

  final replacement = '${workspace.group(0)}$workspaceEntry\n';
  pubspec.writeAsStringSync(
    source.replaceRange(
      workspace.start,
      workspace.end,
      replacement,
    ),
  );
}

Future<void> _run(
  Directory workingDirectory,
  String executable,
  List<String> arguments,
) async {
  stdout.writeln('\n> ${[executable, ...arguments].join(' ')}');
  final process = await Process.start(
    executable,
    arguments,
    workingDirectory: workingDirectory.path,
    mode: ProcessStartMode.inheritStdio,
  );
  final result = await process.exitCode;
  if (result != 0) exit(result);
}

_Options _parseArguments(List<String> arguments) {
  String? moduleName;
  String? featureName;
  String? description;
  String? repositoryRoot;
  var runCodegen = true;

  for (var index = 0; index < arguments.length; index++) {
    final argument = arguments[index];
    switch (argument) {
      case '-h' || '--help':
        return const _Options(showHelp: true);
      case '--feature':
        featureName = _optionValue(arguments, ++index, argument);
        continue;
      case '--description':
        description = _optionValue(arguments, ++index, argument);
        continue;
      case '--root':
        repositoryRoot = _optionValue(arguments, ++index, argument);
        continue;
      case '--no-codegen':
        runCodegen = false;
        continue;
      default:
        if (argument.startsWith('-')) {
          _usageError('Unknown option: $argument');
        }
        if (moduleName != null) {
          _usageError('Only one module_name is allowed.');
        }
        moduleName = argument;
    }
  }

  return _Options(
    moduleName: moduleName,
    featureName: featureName,
    description: description,
    repositoryRoot: repositoryRoot,
    runCodegen: runCodegen,
  );
}

String _optionValue(List<String> arguments, int index, String option) {
  if (index >= arguments.length || arguments[index].startsWith('-')) {
    _usageError('$option requires a value.');
  }
  return arguments[index];
}

Never _usageError(String message) {
  stderr
    ..writeln(message)
    ..writeln()
    ..write(_usage);
  exit(64);
}

void _validateName(String value, String label) {
  if (!RegExp(r'^[a-z][a-z0-9]*(_[a-z][a-z0-9]*)*$').hasMatch(value)) {
    _usageError(
      '$label must use lower snake_case and start with a letter: $value',
    );
  }
}

String _toPascalCase(String value) => value
    .split('_')
    .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
    .join();

Directory _resolveRepositoryRoot(String path) {
  final directory = Directory(path).absolute;
  if (!directory.existsSync()) {
    stderr.writeln('Repository root does not exist: $path');
    exit(1);
  }
  return Directory(directory.resolveSymbolicLinksSync());
}

Directory _findRepositoryRoot() {
  var current = Directory.current.absolute;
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
    if (parent.path == current.path) {
      stderr.writeln(
        'Could not find the repository root from ${Directory.current.path}.',
      );
      exit(1);
    }
    current = parent;
  }
}

void _validateRepositoryRoot(Directory root) {
  if (!File.fromUri(root.uri.resolve('pubspec.yaml')).existsSync()) {
    stderr.writeln('Root pubspec.yaml was not found in ${root.path}.');
    exit(1);
  }
  if (!Directory.fromUri(root.uri.resolve('modules/')).existsSync()) {
    stderr.writeln('Modules directory was not found in ${root.path}.');
    exit(1);
  }
}

class _Options {
  const _Options({
    this.moduleName,
    this.featureName,
    this.description,
    this.repositoryRoot,
    this.runCodegen = true,
    this.showHelp = false,
  });

  final String? moduleName;
  final String? featureName;
  final String? description;
  final String? repositoryRoot;
  final bool runCodegen;
  final bool showHelp;
}
