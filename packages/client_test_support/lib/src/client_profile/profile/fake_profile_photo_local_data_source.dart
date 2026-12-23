// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'dart:io';

import 'package:client_profile/src/common/data/datasources/profile_photo_local_data_source.dart';

/// The photo files of the device as a set of names: a widget test has no
/// folders of an app, and the real one would look into those of the machine
/// that runs the test. The pictures in memory are the real ones of Flutter.
class FakeProfilePhotoLocalDataSource extends ProfilePhotoLocalDataSourceImpl {
  /// The photo files on the device; a test adds the ones it needs.
  final Set<String> files = {};

  /// Whether nothing can be cleared or deleted.
  bool isBroken = false;

  @override
  void clearMemory() {
    if (isBroken) throw StateError('The memory cannot be cleared.');
    super.clearMemory();
  }

  @override
  Future<void> deleteFiles() async {
    if (isBroken) throw const FileSystemException('Cannot delete');
    files.clear();
  }
}
