import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';

/// The hex value (`#RRGGBB`) of the `Schemes` colour [name] (for example
/// `Schemes/Primary`) in the [mode] (`Light` or `Dark`) of the colour export
/// in `config/design/`.
///
/// The tests compare the catalogue with the export itself, so they hold for
/// any palette an app puts there.
String schemeHex(String mode, String name) {
  final hex = _schemes(mode)[name];
  if (hex == null) {
    throw StateError('$name is not in config/design/$mode.tokens.json');
  }
  return hex;
}

final Map<String, Map<String, String>> _cache = {};

Map<String, String> _schemes(String mode) =>
    _cache.putIfAbsent(mode, () => _read(mode));

Map<String, String> _read(String mode) {
  var directory = Directory.current;
  while (!File(
    '${directory.path}/config/design/$mode.tokens.json',
  ).existsSync()) {
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('config/design/$mode.tokens.json was not found');
    }
    directory = parent;
  }
  final file = File('${directory.path}/config/design/$mode.tokens.json');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final schemes = json['Schemes'] as Map<String, dynamic>;
  return {
    for (final entry in schemes.entries)
      'Schemes/${entry.key}': _hexOf(entry.value as Map<String, dynamic>),
  };
}

String _hexOf(Map<String, dynamic> variable) {
  final value = variable[r'$value'] as Map<String, dynamic>;
  return value['hex'] as String;
}

/// `#RRGGBB` of [color], the way the catalogue prints a colour.
String hexOf(Color color) {
  final rgb = (color.toARGB32() & 0xFFFFFF).toRadixString(16);
  return '#${rgb.padLeft(6, '0').toUpperCase()}';
}
