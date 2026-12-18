// The sample classes live in the module's src/.
// ignore_for_file: implementation_imports

import 'dart:io';

import 'package:client_profile/src/common/data/sample/sample_avatar_files.dart';

/// Keeps the picture of the sample account in memory: a widget test cannot
/// wait for file writes. Writes answer a new address each time.
class InMemoryAvatarFiles extends SampleAvatarFiles {
  InMemoryAvatarFiles() : super.inDirectory(_unused);

  static Future<Directory> _unused() =>
      throw UnsupportedError('The pictures stay in memory.');

  /// The bytes of the picture now, null when there is none.
  List<int>? stored;

  int _counter = 0;

  @override
  Future<String> write(List<int> bytes) async {
    stored = bytes;
    return 'https://avatars.test/avatar-${++_counter}.jpg';
  }

  @override
  Future<void> delete() async => stored = null;
}
