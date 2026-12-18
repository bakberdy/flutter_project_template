import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps the picture of the sample account as a file in the documents folder
/// of the app, so it stays on the device between runs and goes with the
/// account.
@singleton
class SampleAvatarFiles {
  SampleAvatarFiles() : _directory = getApplicationDocumentsDirectory;

  /// For tests: keeps the pictures in [directory].
  SampleAvatarFiles.inDirectory(Future<Directory> Function() directory)
    : _directory = directory;

  final Future<Directory> Function() _directory;

  /// Replaces the stored picture and returns its `file:` address. The name
  /// changes with every picture, so an image cache never shows an old one.
  Future<String> write(List<int> bytes) async {
    await delete();
    final directory = await _directory();
    final file = File(
      '${directory.path}/avatar_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file.uri.toString();
  }

  /// Deletes every stored picture.
  Future<void> delete() async {
    final directory = await _directory();
    if (!directory.existsSync()) return;
    for (final entry in directory.listSync()) {
      if (entry is File && entry.uri.pathSegments.last.startsWith('avatar_')) {
        await entry.delete();
      }
    }
  }
}
