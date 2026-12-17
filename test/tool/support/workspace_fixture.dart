import 'dart:io';
import 'dart:isolate';

/// The workspace root, found from the package config of the running test.
Future<Directory> workspaceRoot() async {
  final config = await Isolate.packageConfig;
  var dir = config == null
      ? Directory.current.absolute
      : File.fromUri(config).parent;
  while (true) {
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (pubspec.existsSync() &&
        RegExp(
          '^workspace:',
          multiLine: true,
        ).hasMatch(pubspec.readAsStringSync())) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('Workspace root not found');
    }
    dir = parent;
  }
}

/// Copies [paths] (files or directories, workspace-relative) of [source] into
/// [destination], keeping their relative paths.
void copyPaths(
  Directory source,
  Directory destination,
  Iterable<String> paths,
) {
  for (final path in paths) {
    final type = FileSystemEntity.typeSync('${source.path}/$path');
    if (type == FileSystemEntityType.file) {
      final target = File('${destination.path}/$path')
        ..parent.createSync(recursive: true);
      File('${source.path}/$path').copySync(target.path);
    } else if (type == FileSystemEntityType.directory) {
      for (final entity in Directory(
        '${source.path}/$path',
      ).listSync(recursive: true)) {
        if (entity is! File) continue;
        final relative = entity.path.substring(source.path.length + 1);
        final target = File('${destination.path}/$relative')
          ..parent.createSync(recursive: true);
        entity.copySync(target.path);
      }
    } else {
      throw StateError('Missing fixture path: $path');
    }
  }
}

/// Runs a Dart script of the workspace in [workingDirectory] and returns the
/// process result.
Future<ProcessResult> runDartScript(
  Directory workspace,
  String script,
  List<String> arguments, {
  Directory? workingDirectory,
  Map<String, String>? environment,
}) => Process.run(
  Platform.resolvedExecutable,
  ['${workspace.path}/$script', ...arguments],
  workingDirectory: workingDirectory?.path ?? workspace.path,
  environment: environment,
);
