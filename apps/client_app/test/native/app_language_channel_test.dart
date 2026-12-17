import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The per-app language channel is named three times: in Dart, in
/// `MainActivity.kt` and in `AppDelegate.swift`. A difference in any of them
/// fails silently (the Dart side sees a missing plugin and hides the row), so
/// the three names must be equal.
void main() {
  const dartFile =
      'modules/client_preferences/lib/src/features/user_preferences/'
      'data/datasources/system_app_language_data_source.dart';
  final kotlinFile = _mainActivity();
  const swiftFile = 'apps/client_app/ios/Runner/AppDelegate.swift';

  String channelIn(String path, RegExp pattern) {
    final text = File('${_repositoryRoot().path}/$path').readAsStringSync();
    final match = pattern.firstMatch(text);
    expect(match, isNotNull, reason: 'no channel name in $path');
    return match?.group(1) ?? '';
  }

  test('Dart, Android and iOS use one channel name', () {
    final dart = channelIn(dartFile, RegExp(r"MethodChannel\('([^']+)'\)"));
    final kotlin = channelIn(
      kotlinFile,
      RegExp(r'MethodChannel\([^"]*"([^"]+)"\)'),
    );
    final swift = channelIn(swiftFile, RegExp(r'name: "([^"]+)"'));

    expect(dart, isNotEmpty);
    expect(kotlin, dart);
    expect(swift, dart);
  });
}

/// `MainActivity.kt`, wherever the Kotlin package of the app puts it.
String _mainActivity() {
  const kotlinRoot = 'apps/client_app/android/app/src/main/kotlin';
  final root = _repositoryRoot().path;
  final file = Directory('$root/$kotlinRoot')
      .listSync(recursive: true)
      .whereType<File>()
      .singleWhere((file) => file.path.endsWith('/MainActivity.kt'));
  return file.path.substring(root.length + 1);
}

/// The repository root, found from the working directory upwards.
Directory _repositoryRoot() {
  var directory = Directory.current.absolute;
  while (!File('${directory.path}/architecture.yaml').existsSync()) {
    final parent = directory.parent;
    if (parent.path == directory.path) fail('repository root not found');
    directory = parent;
  }
  return directory;
}
