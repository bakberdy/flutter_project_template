import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _package = 'shared';
const _workspacePath = 'modules/$_package';
const _assetChannel = 'flutter/assets';

/// Whether the tests were started from the workspace root
/// (`flutter test modules/shared`) instead of the package directory.
bool get _startedFromWorkspaceRoot => Directory(_workspacePath).existsSync();

/// A file of this package, wherever the tests were started.
File packageFile(String path) =>
    File(_startedFromWorkspaceRoot ? '$_workspacePath/$path' : path);

/// A directory of this package, wherever the tests were started.
Directory packageDirectory(String path) =>
    Directory(_startedFromWorkspaceRoot ? '$_workspacePath/$path' : path);

/// Makes the assets of this package, and of `design_system` whose
/// components it uses, loadable in every way the tests run.
///
/// Started in the package directory, `flutter test` bundles the assets
/// declared in `pubspec.yaml` (dependencies included) and this does nothing:
/// the tests read the real bundle. Started from the workspace root, it
/// bundles the root package, which has no assets; then the asset channel
/// serves the files from disk, but only those under a folder declared in the
/// owning package's `flutter: assets:`, so an undeclared or missing asset
/// still fails.
void usePackageAssets() {
  if (!_startedFromWorkspaceRoot) return;

  final packages = {
    for (final package in [_package, 'design_system'])
      'packages/$package/': (
        root: 'modules/$package',
        declared: [
          for (final line in File(
            'modules/$package/pubspec.yaml',
          ).readAsLinesSync())
            if (line.trim().startsWith('- assets/')) line.trim().substring(2),
        ],
      ),
  };

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(_assetChannel, (message) async {
          if (message == null) return null;
          final key = Uri.decodeFull(utf8.decode(message.buffer.asUint8List()));
          for (final MapEntry(key: prefix, value: package)
              in packages.entries) {
            if (!key.startsWith(prefix)) continue;
            final path = key.substring(prefix.length);
            final file = File('${package.root}/$path');
            if (!package.declared.any(path.startsWith) || !file.existsSync()) {
              return null;
            }
            return ByteData.sublistView(file.readAsBytesSync());
          }
          return null;
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(_assetChannel, null);
  });
}

/// The file of a bundle key as the generated asset classes give it
/// (`packages/shared/assets/...`).
File assetFile(String key) =>
    packageFile(key.substring('packages/$_package/'.length));
