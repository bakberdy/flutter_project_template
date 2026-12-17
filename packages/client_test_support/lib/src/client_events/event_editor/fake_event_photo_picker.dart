// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_access_denied_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The device camera and gallery picker, which the tests cannot drive
/// (`image_picker` is a plugin): [next] is what the Organizer "chooses" on
/// the next open, and [denied] makes the device refuse the access.
class FakeEventPhotoPicker implements EventPhotoPicker {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const pickOp = 'event_photo_picker.pick';

  /// The files the next open of the picker answers with.
  List<AppPickedFile> next = const [];

  /// The device refuses the camera and the photo library.
  bool denied = false;

  /// The limit and the source the last open was asked for.
  int? lastLimit;
  PhotoSource? lastSource;

  /// A JPEG file of [kilobytes] KB.
  static AppPickedFile jpeg(String name, {int kilobytes = 100}) =>
      AppPickedFile(
        bytes: List.filled(kilobytes * 1024, 1),
        filename: name,
        sourcePath: '/tmp/$name',
        contentType: 'image/jpeg',
      );

  @override
  FutureEither<List<AppPickedFile>> pick(PhotoSource source, int limit) async {
    await FakeCallControl.instance.enter(pickOp);
    lastLimit = limit;
    lastSource = source;
    if (denied) {
      return Left(
        EventPhotoAccessDeniedFailure(
          photoSource: source,
          source: '$runtimeType.pick',
        ),
      );
    }
    return Right(next.take(limit).toList());
  }
}
