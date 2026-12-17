import 'dart:io';

import 'png.dart';

/// A problem in the inputs of the generator (a missing key, a missing anchor
/// in a native file). The message is printed as is and the run fails.
final class ConfigException implements Exception {
  ConfigException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// One file the generator owns. Parts return outputs; the runner compares
/// them with the disk (`--check`) or writes the stale ones.
sealed class Output {
  const Output(this.path);

  /// Repository-relative path with `/` separators.
  final String path;

  bool isCurrent(Directory root);

  void write(Directory root);
}

File _file(Directory root, String path) => File('${root.path}/$path');

/// A text file written byte for byte.
final class TextOutput extends Output {
  const TextOutput(super.path, this.content);

  final String content;

  @override
  bool isCurrent(Directory root) {
    final file = _file(root, path);
    return file.existsSync() && file.readAsStringSync() == content;
  }

  @override
  void write(Directory root) {
    final file = _file(root, path);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }
}

/// A PNG file. It counts as current when its pixels equal [image], so a
/// different but equivalent encoding never makes the output stale.
final class PngOutput extends Output {
  const PngOutput(super.path, this.image);

  final RgbaImage image;

  @override
  bool isCurrent(Directory root) {
    final existing = readPng(_file(root, path).path);
    return existing != null && existing.samePixelsAs(image);
  }

  @override
  void write(Directory root) {
    final file = _file(root, path);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(encodePng(image));
  }
}

/// A binary file (a font) copied byte for byte.
final class BinaryOutput extends Output {
  const BinaryOutput(super.path, this.bytes);

  final List<int> bytes;

  @override
  bool isCurrent(Directory root) {
    final file = _file(root, path);
    if (!file.existsSync()) return false;
    final existing = file.readAsBytesSync();
    if (existing.length != bytes.length) return false;
    for (var i = 0; i < bytes.length; i++) {
      if (existing[i] != bytes[i]) return false;
    }
    return true;
  }

  @override
  void write(Directory root) {
    final file = _file(root, path);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes);
  }
}

/// A file that must not exist (a copy whose source is gone). It is current
/// when the file is absent; writing deletes it.
final class DeleteOutput extends Output {
  const DeleteOutput(super.path);

  @override
  bool isCurrent(Directory root) => !_file(root, path).existsSync();

  @override
  void write(Directory root) {
    final file = _file(root, path);
    if (file.existsSync()) file.deleteSync();
  }
}

/// Reads a repository file the generator patches in place.
String readSource(Directory root, String path) {
  final file = _file(root, path);
  if (!file.existsSync()) {
    throw ConfigException('Missing file $path.');
  }
  return file.readAsStringSync();
}

/// Replaces the first match of [pattern] in [source] and fails with a clear
/// message when the anchor is gone, so a hand edit of a native file never
/// silently stops the generator from writing its values.
String patch(
  String source,
  RegExp pattern,
  String Function(Match match) replacement, {
  required String path,
  required String what,
}) {
  final match = pattern.firstMatch(source);
  if (match == null) {
    throw ConfigException(
      'Cannot find $what in $path. apply_config.dart writes it in place; '
      'restore the surrounding lines.',
    );
  }
  return source.replaceRange(match.start, match.end, replacement(match));
}
