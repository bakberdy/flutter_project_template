import 'dart:convert';
import 'dart:io';

import 'brand_files.dart';
import 'outputs.dart';

const _designDirectory = 'config/design';

/// The generated constants file; `ds_palette.dart` declares it as a part.
const _outputPath =
    'modules/design_system/lib/src/foundation/tokens/ds_palette.g.dart';

/// The only group of the Figma export that is read (D37).
const _schemesGroup = 'Schemes';

/// Groups of the export that exist and are deliberately not read. A group
/// that is in neither list fails the run, so a new group is a decision.
const _ignoredGroups = {'State Layers', 'Extended Colors', 'Add-ons'};

/// The variables of `Schemes`, in the field order of `DsPalette`: the 49
/// Material 3 roles plus the brand pair. A variable that is missing, renamed
/// or extra in the export fails the run; a new role needs a field in the class
/// first.
const _variables = [
  'Primary',
  'On Primary',
  'Primary Container',
  'On Primary Container',
  'Secondary',
  'On Secondary',
  'Secondary Container',
  'On Secondary Container',
  'Tertiary',
  'On Tertiary',
  'Tertiary Container',
  'On Tertiary Container',
  'Error',
  'On Error',
  'Error Container',
  'On Error Container',
  'Background',
  'On Background',
  'Surface',
  'On Surface',
  'Surface Variant',
  'On Surface Variant',
  'Outline',
  'Outline Variant',
  'Inverse Surface',
  'Inverse On Surface',
  'Inverse Primary',
  'Surface Tint',
  'Shadow',
  'Scrim',
  'Surface Dim',
  'Surface Bright',
  'Surface Container Lowest',
  'Surface Container Low',
  'Surface Container',
  'Surface Container High',
  'Surface Container Highest',
  'Primary Fixed',
  'Primary Fixed Dim',
  'On Primary Fixed',
  'On Primary Fixed Variant',
  'Secondary Fixed',
  'Secondary Fixed Dim',
  'On Secondary Fixed',
  'On Secondary Fixed Variant',
  'Tertiary Fixed',
  'Tertiary Fixed Dim',
  'On Tertiary Fixed',
  'On Tertiary Fixed Variant',
  'Brand',
  'On Brand',
];

/// Writes the light and dark palette constants of the design system from
/// `config/design/Light.tokens.json` and `Dark.tokens.json`. The palette class
/// is hand-written; only its values are generated (D40).
List<Output> paletteOutputs(Directory root, List<BrandFile> brands) {
  final light = _readMode(root, 'Light');
  final dark = _readMode(root, 'Dark');
  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('//')
    ..writeln('// Source: $_designDirectory/Light.tokens.json and')
    ..writeln('// $_designDirectory/Dark.tokens.json (the Figma export).')
    ..writeln('// Run `make config` to regenerate.')
    ..writeln()
    ..writeln('// The two palettes are different objects with the same type.')
    ..writeln('// ignore_for_file: use_named_constants')
    ..writeln()
    ..writeln("part of 'ds_palette.dart';")
    ..writeln();
  _writePalette(buffer, '_lightPalette', light);
  buffer.writeln();
  _writePalette(buffer, '_darkPalette', dark);
  return [TextOutput(_outputPath, '$buffer')];
}

void _writePalette(
  StringBuffer buffer,
  String name,
  Map<String, String> colors,
) {
  buffer.writeln('const $name = DsPalette(');
  for (final variable in _variables) {
    buffer.writeln('  ${_fieldName(variable)}: Color(${colors[variable]}),');
  }
  buffer.writeln(');');
}

/// `On Primary Container` becomes `onPrimaryContainer`.
String _fieldName(String variable) {
  final words = variable.split(' ');
  return words.first.toLowerCase() +
      words
          .skip(1)
          .map((word) => word[0].toUpperCase() + word.substring(1))
          .join();
}

/// The `Color` literal of every `Schemes` variable of one mode file.
Map<String, String> _readMode(Directory root, String mode) {
  final path = '$_designDirectory/$mode.tokens.json';
  final file = File('${root.path}/$path');
  if (!file.existsSync()) {
    throw ConfigException('Missing file $path (the Figma export of $mode).');
  }
  final Object? json;
  try {
    json = jsonDecode(file.readAsStringSync());
  } on FormatException catch (error) {
    throw ConfigException('$path is not valid JSON: ${error.message}');
  }
  if (json is! Map<String, Object?>) {
    throw ConfigException('$path must hold one JSON object.');
  }

  for (final group in json.keys) {
    // `$extensions` and other `$` keys are export metadata, not groups.
    if (group.startsWith(r'$') ||
        group == _schemesGroup ||
        _ignoredGroups.contains(group)) {
      continue;
    }
    throw ConfigException(
      'Unknown group "$group" in $path. Only "$_schemesGroup" is read; '
      'groups that are ignored on purpose: ${_ignoredGroups.join(', ')}. '
      'Add the new group to the ignore list in tool/generation/src/palette.dart '
      'or remove it from the export.',
    );
  }

  final schemes = json[_schemesGroup];
  if (schemes == null) {
    throw ConfigException('$path has no "$_schemesGroup" group.');
  }
  if (schemes is! Map<String, Object?>) {
    throw ConfigException('"$_schemesGroup" in $path must be an object.');
  }
  final missing = _variables.where((name) => !schemes.containsKey(name));
  final extra = schemes.keys.where((name) => !_variables.contains(name));
  if (missing.isNotEmpty || extra.isNotEmpty) {
    throw ConfigException(
      '"$_schemesGroup" in $path does not match the palette'
      '${missing.isEmpty ? '' : '; missing: ${missing.join(', ')}'}'
      '${extra.isEmpty ? '' : '; unexpected: ${extra.join(', ')}'}. '
      'The palette class has one field per variable.',
    );
  }

  return {
    for (final name in _variables)
      name: _readColor(schemes[name], path: path, variable: name),
  };
}

/// Reads one Figma color token (`$type: color`, an sRGB `$value` with
/// `components` and `alpha`) into a `0xAARRGGBB` literal.
String _readColor(
  Object? token, {
  required String path,
  required String variable,
}) {
  ConfigException unreadable(String why) =>
      ConfigException('Cannot read "$_schemesGroup/$variable" in $path: $why.');

  if (token is! Map<String, Object?>) {
    throw unreadable('it is not a token object');
  }
  if (token[r'$type'] != 'color') {
    throw unreadable(r'$type is not "color"');
  }
  final value = token[r'$value'];
  if (value is! Map<String, Object?>) {
    throw unreadable(r'$value is not a color object (an alias is not read)');
  }
  if (value['colorSpace'] != 'srgb') {
    throw unreadable(
      'colorSpace is ${jsonEncode(value['colorSpace'])}, '
      'only "srgb" is read',
    );
  }
  final components = value['components'];
  if (components is! List<Object?> ||
      components.length != 3 ||
      components.any((c) => c is! num || c < 0 || c > 1)) {
    throw unreadable('components must be three numbers from 0 to 1');
  }
  final alpha = value.containsKey('alpha') ? value['alpha'] : 1;
  if (alpha is! num || alpha < 0 || alpha > 1) {
    throw unreadable('alpha must be a number from 0 to 1');
  }

  String byte(num channel) =>
      (channel * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
  return '0x${byte(alpha)}${components.whereType<num>().map(byte).join()}';
}
