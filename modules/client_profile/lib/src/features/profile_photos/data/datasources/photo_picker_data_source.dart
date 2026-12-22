import 'dart:io';

import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// The device photo library, the camera and the system crop editor: a circle
/// crop. The editor writes a JPEG.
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
    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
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
    final bytes = await File(cropped.path).readAsBytes();
    return AppPickedFile(
      bytes: bytes,
      filename: cropped.path.split('/').last,
      sourcePath: cropped.path,
      contentType: 'image/jpeg',
    );
  }
}
