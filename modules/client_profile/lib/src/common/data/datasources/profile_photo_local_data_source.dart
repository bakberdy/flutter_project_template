import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// The profile photos on this device: the pictures Flutter holds decoded in
/// memory, and photo files in the folders of the app. A method throws when it
/// fails; the repository maps that.
///
/// The app shows a photo from memory only (`resolveMediaImage`) and deletes
/// the copies of the photo picker once it has read them. A photo file is
/// therefore one of an older version, or of a photo change that was cut off.
abstract interface class ProfilePhotoLocalDataSource {
  /// Drops every picture from memory. One that is still loading is not added
  /// afterwards.
  void clearMemory();

  /// Deletes the photo files. One that cannot be deleted does not keep the
  /// others.
  Future<void> deleteFiles();
}

@LazySingleton(as: ProfilePhotoLocalDataSource)
class ProfilePhotoLocalDataSourceImpl implements ProfilePhotoLocalDataSource {
  const ProfilePhotoLocalDataSourceImpl();

  /// What older versions kept: a folder of pictures, and its index with their
  /// addresses in the support folder.
  static const _oldCache = 'libCachedImageData';

  /// The copies of `image_picker` and `image_cropper`. On Android the picker
  /// names them with a UUID: a folder for a photo of the library, a `.jpg`
  /// file for one of the camera.
  static final _pickerCopy = RegExp(
    '^(image_(picker|cropper).*'
    r'|[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}(\d*\.jpg)?)$',
  );

  @override
  void clearMemory() => PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();

  @override
  Future<void> deleteFiles() => Future.wait([
    _deleteIn(getTemporaryDirectory, _isPhoto),
    // The plugins write to `tmp` on iOS, which is another folder there.
    if (defaultTargetPlatform == TargetPlatform.iOS)
      _deleteIn(() async => Directory.systemTemp, _isPhoto),
    _deleteIn(getApplicationSupportDirectory, _isOldCache),
  ]);

  static bool _isOldCache(String name) => name.startsWith(_oldCache);

  static bool _isPhoto(String name) =>
      _isOldCache(name) || _pickerCopy.hasMatch(name);

  Future<void> _deleteIn(
    Future<Directory> Function() folder,
    bool Function(String name) matches,
  ) async {
    final entries = await (await folder()).list(followLinks: false).toList();
    await Future.wait([
      for (final entry in entries)
        if (matches(entry.path.split('/').last)) _delete(entry),
    ]);
  }

  Future<void> _delete(FileSystemEntity entry) async {
    try {
      await entry.delete(recursive: true);
    } on PathNotFoundException {
      // Gone already: the system empties these folders too.
      return;
    }
  }
}
