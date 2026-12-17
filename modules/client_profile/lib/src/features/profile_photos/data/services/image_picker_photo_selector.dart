import 'dart:io';

import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// The device photo picker and the system crop editor (BRQ-02 S9 step 2):
/// a circle for the avatar, 3:1 for the cover. The editor writes a JPEG.
@Singleton(as: PhotoSelector)
class ImagePickerPhotoSelector implements PhotoSelector {
  const ImagePickerPhotoSelector();

  static const _accessDeniedCodes = {'photo_access_denied'};

  @override
  FutureEither<AppPickedFile?> select(
    PhotoKind kind, {
    required String editorTitle,
  }) async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null) return const Right(null);
      final avatar = kind == PhotoKind.avatar;
      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: avatar
            ? const CropAspectRatio(ratioX: 1, ratioY: 1)
            : const CropAspectRatio(ratioX: 3, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: editorTitle,
            cropStyle: avatar ? CropStyle.circle : CropStyle.rectangle,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: editorTitle,
            cropStyle: avatar ? CropStyle.circle : CropStyle.rectangle,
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
