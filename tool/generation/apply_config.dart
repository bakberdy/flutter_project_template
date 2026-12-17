import 'dart:io';

import 'src/admin_web.dart';
import 'src/brand_files.dart';
import 'src/deep_links.dart';
import 'src/fonts.dart';
import 'src/ios_identity.dart';
import 'src/ios_permissions.dart';
import 'src/outputs.dart';
import 'src/palette.dart';

const _usage = '''
Write every native file that holds a brand value from the brand files.

Usage:
  dart run tool/generation/apply_config.dart [options]

Reads config/brand/brand.<flavor>.json (and GOOGLE_IOS_CLIENT_ID from
config/env/client/config.<flavor>.json when that file exists), the Figma color
export config/design/{Light,Dark}.tokens.json and the fonts in
config/design/fonts/, and writes the generated files. Running it twice changes
nothing. Never edit a generated file by hand; edit its source and run
`make config`.

Options:
  --check        Write nothing; list the stale files and exit 1 when any
                 generated file is not current.
  --root <path>  Repository root. Defaults to auto-detection.
  -h, --help     Show this help.
''';

/// The parts of the generator.
const _parts = <List<Output> Function(Directory, List<BrandFile>)>[
  iosIdentityOutputs,
  iosPermissionOutputs,
  deepLinkOutputs,
  adminWebOutputs,
  paletteOutputs,
  fontOutputs,
];

/// Generates the outputs of every part for the repository at [root].
List<Output> generateOutputs(Directory root) {
  final brands = loadBrandFiles(root);
  return [for (final part in _parts) ...part(root, brands)];
}

Future<void> main(List<String> arguments) async {
  exitCode = applyConfig(arguments, out: stdout, err: stderr);
}

/// Runs the generator and returns the process exit code: 0 on success, 1 when
/// the inputs are wrong or `--check` finds a stale file, 64 on a usage error.
int applyConfig(
  List<String> arguments, {
  required StringSink out,
  required StringSink err,
}) {
  var check = false;
  String? rootPath;
  for (var i = 0; i < arguments.length; i++) {
    switch (arguments[i]) {
      case '--check':
        check = true;
      case '--root':
        if (i + 1 >= arguments.length) {
          return _usageError(err, 'Missing value after --root.');
        }
        rootPath = arguments[++i];
      case '-h' || '--help':
        out.write(_usage);
        return 0;
      default:
        return _usageError(err, 'Unknown argument: ${arguments[i]}');
    }
  }

  final Directory root;
  if (rootPath != null) {
    root = Directory(rootPath).absolute;
  } else {
    final found = _findRepositoryRoot();
    if (found == null) {
      return _usageError(err, 'Could not find the repository root.');
    }
    root = found;
  }

  final List<Output> outputs;
  try {
    outputs = generateOutputs(root);
  } on ConfigException catch (error) {
    err.writeln('apply_config: $error');
    return 1;
  }

  final stale = [
    for (final output in outputs)
      if (!output.isCurrent(root)) output,
  ];

  if (check) {
    if (stale.isEmpty) {
      out.writeln('Config is current (${outputs.length} generated files).');
      return 0;
    }
    err
      ..writeln('Config is stale: ${stale.length} generated file(s) differ.')
      ..writeln(stale.map((output) => '  ${output.path}').join('\n'))
      ..writeln('Run `make config` and commit the result.');
    return 1;
  }

  for (final output in stale) {
    output.write(root);
    out.writeln('updated ${output.path}');
  }
  out.writeln(
    stale.isEmpty
        ? 'Config is current, nothing to write.'
        : '${stale.length} of ${outputs.length} generated files updated.',
  );
  return 0;
}

Directory? _findRepositoryRoot() {
  var current = Directory.current.absolute;
  while (true) {
    if (File('${current.path}/pubspec.yaml').existsSync() &&
        Directory('${current.path}/config/brand').existsSync()) {
      return current;
    }
    final parent = current.parent;
    if (parent.path == current.path) return null;
    current = parent;
  }
}

int _usageError(StringSink err, String message) {
  err
    ..writeln(message)
    ..write(_usage);
  return 64;
}
