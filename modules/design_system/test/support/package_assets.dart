import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _package = 'design_system';
const _workspacePath = 'modules/$_package';
const _assetChannel = 'flutter/assets';

/// Whether the tests were started from the workspace root
/// (`flutter test modules/design_system`) instead of the package directory.
bool get _startedFromWorkspaceRoot => Directory(_workspacePath).existsSync();

/// A file of this package, wherever the tests were started.
File packageFile(String path) =>
    File(_startedFromWorkspaceRoot ? '$_workspacePath/$path' : path);

/// A directory of this package, wherever the tests were started.
Directory packageDirectory(String path) =>
    Directory(_startedFromWorkspaceRoot ? '$_workspacePath/$path' : path);

/// Makes the assets of this package loadable in every way the tests run.
///
/// Started in the package directory, `flutter test` bundles the assets
/// declared in `pubspec.yaml` and this does nothing: the tests read the real
/// bundle. Started from the workspace root, it bundles the root package,
/// which has no assets; then the asset channel serves the files from disk,
/// but only those under a folder declared in `flutter: assets:`, so an
/// undeclared or missing asset still fails.
///
/// [inMemory] adds assets that exist only for the test (key -> content), for
/// example a test scene: the design system holds no illustration of its own.
/// With [inMemory] the channel is also served in the package directory, where
/// every other key is read from the bundle `flutter test` wrote to
/// `build/unit_test_assets`.
void usePackageAssets({Map<String, String> inMemory = const {}}) {
  if (!_startedFromWorkspaceRoot && inMemory.isEmpty) return;

  final declared = [
    for (final line in packageFile('pubspec.yaml').readAsLinesSync())
      if (line.trim().startsWith('- assets/')) line.trim().substring(2),
  ];
  const prefix = 'packages/$_package/';

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(_assetChannel, (message) async {
          if (message == null) return null;
          final key = Uri.decodeFull(utf8.decode(message.buffer.asUint8List()));
          final memory = inMemory[key];
          if (memory != null) {
            return ByteData.sublistView(utf8.encode(memory));
          }
          if (!_startedFromWorkspaceRoot) {
            final file = File('build/unit_test_assets/$key');
            return file.existsSync()
                ? ByteData.sublistView(file.readAsBytesSync())
                : null;
          }
          if (!key.startsWith(prefix)) return null;
          final path = key.substring(prefix.length);
          final file = packageFile(path);
          if (!declared.any(path.startsWith) || !file.existsSync()) {
            return null;
          }
          return ByteData.sublistView(file.readAsBytesSync());
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(_assetChannel, null);
  });
}
