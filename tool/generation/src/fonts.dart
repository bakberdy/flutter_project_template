import 'dart:io';

import 'package:yaml/yaml.dart';

import 'brand_files.dart';
import 'outputs.dart';

const _sourceDirectory = 'config/design/fonts';

/// Where the design-system package reads its fonts from. A package cannot
/// declare a font outside its own folder (V2), so the files are copied.
const _targetDirectory = 'modules/design_system/assets/fonts';

const _pubspecPath = 'modules/design_system/pubspec.yaml';

/// Copies every file of `config/design/fonts/` (the source, D31) into the
/// design-system package, keeping relative paths, and removes copies that
/// have no source. The copies stay committed so a fresh clone builds without
/// running the generator.
List<Output> fontOutputs(Directory root, List<BrandFile> brands) {
  final source = Directory('${root.path}/$_sourceDirectory');
  if (!source.existsSync()) {
    throw ConfigException('Missing directory $_sourceDirectory (the fonts).');
  }
  final sources = _files(source);
  final outputs = <Output>[
    for (final entry in sources.entries)
      BinaryOutput(
        '$_targetDirectory/${entry.key}',
        entry.value.readAsBytesSync(),
      ),
  ];

  final target = Directory('${root.path}/$_targetDirectory');
  if (target.existsSync()) {
    for (final relative in _files(target).keys) {
      if (!sources.containsKey(relative)) {
        outputs.add(DeleteOutput('$_targetDirectory/$relative'));
      }
    }
  }

  _checkPubspec(root, sources.keys.toSet());
  return outputs;
}

/// The files under [directory] by relative path with `/` separators. Hidden
/// files (`.DS_Store`) are not fonts and are skipped.
Map<String, File> _files(Directory directory) {
  final prefix = directory.path.length + 1;
  final files = <String, File>{};
  for (final entity in directory.listSync(recursive: true)) {
    if (entity is! File) continue;
    final relative = entity.path.substring(prefix).replaceAll(r'\', '/');
    if (relative.split('/').any((part) => part.startsWith('.'))) continue;
    files[relative] = entity;
  }
  return Map.fromEntries(
    files.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );
}

/// Fails when the pubspec of the design system lists a font file that the
/// copy will not provide, so the build never breaks on a missing asset.
void _checkPubspec(Directory root, Set<String> available) {
  final pubspec = loadYaml(readSource(root, _pubspecPath));
  final flutter = pubspec is YamlMap ? pubspec['flutter'] : null;
  final families = flutter is YamlMap ? flutter['fonts'] : null;
  if (families is! YamlList) return;
  const prefix = 'assets/fonts/';
  for (final family in families) {
    final fonts = family is YamlMap ? family['fonts'] : null;
    if (fonts is! YamlList) continue;
    for (final font in fonts) {
      final asset = font is YamlMap ? font['asset'] : null;
      if (asset is! String || !asset.startsWith(prefix)) continue;
      if (!available.contains(asset.substring(prefix.length))) {
        throw ConfigException(
          '$_pubspecPath lists the font $asset, but $_sourceDirectory/'
          '${asset.substring(prefix.length)} does not exist.',
        );
      }
    }
  }
}
