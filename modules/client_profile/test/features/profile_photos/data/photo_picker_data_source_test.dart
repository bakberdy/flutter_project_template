import 'dart:io';

import 'package:client_profile/src/features/profile_photos/data/datasources/photo_picker_data_source.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _picker = MethodChannel('plugins.flutter.io/image_picker');
const _editor = MethodChannel('plugins.hunghd.vn/image_cropper');

void main() {
  late Directory device;
  late File picked;
  late File cropped;
  late List<String> calls;

  /// What the picker and the editor answer: a path, null for a cancelled one,
  /// or an error.
  late Object? Function() onPick;
  late Object? Function() onCrop;

  setUp(() {
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    device = Directory.systemTemp.createTempSync('photo_picker_');
    addTearDown(() => device.deleteSync(recursive: true));
    picked = File('${device.path}/image_picker_1.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    cropped = File('${device.path}/image_cropper_1.jpg');
    calls = [];
    onPick = () => picked.path;
    onCrop = () {
      cropped.writeAsBytesSync([4, 5]);
      return cropped.path;
    };
    messenger
      ..setMockMethodCallHandler(_picker, (call) async {
        calls.add(call.method);
        return onPick();
      })
      ..setMockMethodCallHandler(_editor, (call) async {
        calls.add(call.method);
        return onCrop();
      });
    addTearDown(() {
      messenger
        ..setMockMethodCallHandler(_picker, null)
        ..setMockMethodCallHandler(_editor, null);
    });
  });

  Future<AppPickedFile?> select() => const PhotoPickerDataSourceImpl().select(
    source: PhotoSource.library,
    editorTitle: 'Crop',
  );

  test('gives the cropped photo and leaves no file', () async {
    final photo = await select();

    expect(photo?.bytes, [4, 5]);
    expect(photo?.filename, 'image_cropper_1.jpg');
    expect(photo?.contentType, 'image/jpeg');
    expect(calls, ['pickImage', 'cropImage']);
    expect(device.listSync(), isEmpty);
  });

  test('a cancelled choice opens no editor', () async {
    onPick = () => null;

    expect(await select(), isNull);

    expect(calls, ['pickImage']);
  });

  test('a cancelled crop leaves no file', () async {
    onCrop = () => null;

    expect(await select(), isNull);

    expect(device.listSync(), isEmpty);
  });

  test('a failed crop is reported and leaves no file', () async {
    onCrop = () => throw PlatformException(code: 'crop_error');

    await expectLater(
      select(),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'crop_error'),
      ),
    );

    expect(device.listSync(), isEmpty);
  });

  test('a cropped photo that cannot be read is reported and leaves no '
      'file', () async {
    onCrop = () => cropped.path;

    await expectLater(select(), throwsA(isA<FileSystemException>()));

    expect(device.listSync(), isEmpty);
  });

  test('a copy that cannot be deleted does not fail the photo', () async {
    final crop = onCrop;
    onCrop = () {
      picked.deleteSync();
      return crop();
    };

    expect((await select())?.bytes, [4, 5]);

    expect(device.listSync(), isEmpty);
  });
}
