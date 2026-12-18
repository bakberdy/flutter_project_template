import 'dart:io';

import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// The device photo library, the camera and the system crop editor: a circle
/// crop. The editor writes a JPEG.
@Singleton(as: PhotoSelector)
class ImagePickerPhotoSelector implements PhotoSelector {
  const ImagePickerPhotoSelector();

  static const _accessDeniedCodes = {
    'photo_access_denied',
    'camera_access_denied',
  };

  @override
  FutureEither<AppPickedFile?> select({
    required PhotoSource source,
    required String editorTitle,
  }) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: switch (source) {
          PhotoSource.library => ImageSource.gallery,
          PhotoSource.camera => ImageSource.camera,
        },
      );
      if (picked == null) return const Right(null);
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
      if (cropped == null) return const Right(null);
      final bytes = await File(cropped.path).readAsBytes();
      return Right(
        AppPickedFile(
          bytes: bytes,
          filename: cropped.path.split('/').last,
          sourcePath: cropped.path,
          contentType: 'image/jpeg',
        ),
      );
    } on PlatformException catch (error) {
      if (_accessDeniedCodes.contains(error.code)) {
        return Left(PhotoAccessDeniedFailure(source: '$runtimeType.select'));
      }
      return Left(UnknownFailure(source: '$runtimeType.select'));
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.select'));
    }
  }
}
