import 'dart:io';

import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// The device photo library, the camera and the system crop editor: a circle
/// crop. The editor writes a JPEG.
///
/// The picker hands over a copy of the photo and the editor writes another
/// file. Neither stays on the device: both are deleted before [select] ends,
/// however it ends. The photo in the library is never touched.
abstract interface class PhotoPickerDataSource {
  /// The cropped photo; null when the user cancelled at the picker or the
  /// editor. Throws a `PlatformException` when the platform fails or denies
  /// access.
  Future<AppPickedFile?> select({
    required PhotoSource source,
    required String editorTitle,
  });
}

@Singleton(as: PhotoPickerDataSource)
class PhotoPickerDataSourceImpl implements PhotoPickerDataSource {
  const PhotoPickerDataSourceImpl();

  @override
  Future<AppPickedFile?> select({
    required PhotoSource source,
    required String editorTitle,
  }) async {
    final picked = await ImagePicker().pickImage(
      source: switch (source) {
        PhotoSource.library => ImageSource.gallery,
        PhotoSource.camera => ImageSource.camera,
      },
    );
    if (picked == null) return null;
    try {
      return await _crop(picked.path, editorTitle);
    } finally {
      await _delete(picked.path);
    }
  }

  Future<AppPickedFile?> _crop(String path, String editorTitle) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: editorTitle,
          cropStyle: CropStyle.circle,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: editorTitle,
          cropStyle: CropStyle.circle,
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
        ),
      ],
    );
    if (cropped == null) return null;
    try {
      return AppPickedFile(
        bytes: await File(cropped.path).readAsBytes(),
        filename: cropped.path.split('/').last,
        sourcePath: cropped.path,
        contentType: 'image/jpeg',
      );
    } finally {
      await _delete(cropped.path);
    }
  }

  /// A copy that cannot be deleted does not fail the choice of the photo:
  /// `ProfilePhotoLocalDataSource` deletes it when the session ends.
  Future<void> _delete(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      return;
    }
  }
}
