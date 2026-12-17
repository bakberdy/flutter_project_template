// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What the device photo library and the system crop editor give.
enum FakePhotoChoice {
  /// A cropped JPEG of a few bytes.
  picked,

  /// The user closed the picker or the crop editor.
  cancelled,

  /// Library access is denied (BRQ-02 A20).
  accessDenied,
}

/// The `PhotoSelector` service contract of the photo flow in place of the
/// `image_picker` and `image_cropper` plugins, which cannot run in a widget
/// test. A test sets what the user does with [next] or hands over a file
/// with [file].
class FakePhotoSelector implements PhotoSelector {
  /// The operation a test holds or counts with `FakeCallControl`.
  static const selectOp = 'photo_selector.select';

  /// What the next [select] does.
  FakePhotoChoice next = FakePhotoChoice.picked;

  /// The file [FakePhotoChoice.picked] returns.
  AppPickedFile file = AppPickedFile(
    bytes: List<int>.filled(2048, 7),
    filename: 'photo.jpg',
    sourcePath: '/tmp/photo.jpg',
    contentType: 'image/jpeg',
  );

  /// The kinds the picker was opened for, oldest first.
  final List<PhotoKind> opened = [];

  @override
  FutureEither<AppPickedFile?> select(
    PhotoKind kind, {
    required String editorTitle,
  }) async {
    await FakeCallControl.instance.enter(selectOp);
    opened.add(kind);
    return switch (next) {
      FakePhotoChoice.picked => Right(file),
      FakePhotoChoice.cancelled => const Right(null),
      FakePhotoChoice.accessDenied => const Left(
        PhotoAccessDeniedFailure(source: 'FakePhotoSelector.select'),
      ),
    };
  }
}
