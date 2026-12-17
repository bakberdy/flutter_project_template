// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_safety/src/features/reports/domain/repositories/evidence_picker.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The `EvidencePicker` service contract in place of the `image_picker`
/// plugin, which cannot run in a widget test. A test sets what the user
/// gives with [next] (a list of files, empty when they cancel).
class FakeEvidencePicker implements EvidencePicker {
  /// The operation a test holds or counts with `FakeCallControl`.
  static const pickOp = 'evidence_picker.pick';

  /// What the next [pick] returns (cut to the asked limit by the bloc).
  List<AppPickedFile> next = [photo('screenshot-1.jpg')];

  /// A JPEG of a few bytes named [name].
  static AppPickedFile photo(String name, {int bytes = 2048}) => AppPickedFile(
    bytes: List<int>.filled(bytes, 7),
    filename: name,
    sourcePath: '/tmp/$name',
    contentType: 'image/jpeg',
  );

  /// The limits the picker was opened with, oldest first.
  final List<int> opened = [];

  @override
  FutureEither<List<AppPickedFile>> pick(int limit) async {
    await FakeCallControl.instance.enter(pickOp);
    opened.add(limit);
    return Right(List.of(next));
  }
}
