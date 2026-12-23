import 'dart:async';
import 'dart:io';

import 'package:client_profile/src/common/data/datasources/profile_photo_local_data_source.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDirectory extends Mock implements Directory {}

class _MockFile extends Mock implements File {}

const _uuid = '0b5f0e0c-4a0c-4d5b-9a53-0f7a1c2d3e4f';

void main() {
  const photos = ProfilePhotoLocalDataSourceImpl();

  group('deleteFiles', () {
    late Directory device;
    late Directory temporary;
    late Directory support;
    late Directory systemTemporary;

    setUp(() {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      device = Directory.systemTemp.createTempSync('profile_photos_');
      addTearDown(() => device.deleteSync(recursive: true));
      temporary = Directory('${device.path}/cache')..createSync();
      support = Directory('${device.path}/support')..createSync();
      systemTemporary = Directory('${device.path}/tmp')..createSync();
      const paths = MethodChannel('plugins.flutter.io/path_provider');
      final messenger = binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(
          paths,
          (call) async => switch (call.method) {
            'getTemporaryDirectory' => temporary.path,
            'getApplicationSupportDirectory' => support.path,
            _ => throw MissingPluginException(call.method),
          },
        );
      addTearDown(() => messenger.setMockMethodCallHandler(paths, null));
    });

    void write(Directory folder, String name) =>
        File('${folder.path}/$name').createSync(recursive: true);

    /// The paths of the files left on the device.
    List<String> left() => [
      for (final entry in device.listSync(recursive: true))
        if (entry is File) entry.path.substring(device.path.length + 1),
    ]..sort();

    Future<void> delete({
      TargetPlatform platform = TargetPlatform.android,
      Directory Function(String path)? createDirectory,
    }) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        await IOOverrides.runZoned(
          photos.deleteFiles,
          createDirectory: createDirectory,
          getSystemTempDirectory: () => systemTemporary,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    }

    test('deletes the pictures and the index of older versions', () async {
      write(temporary, 'libCachedImageData/$_uuid.jpg');
      write(temporary, 'libCachedImageData/orphan.jpg');
      write(support, 'libCachedImageData.db');
      write(support, 'libCachedImageData.db-journal');
      write(support, 'libCachedImageData.json');

      await delete();

      expect(left(), isEmpty);
      expect(temporary.listSync(), isEmpty, reason: 'the folder goes too');
    });

    for (final (kind, name) in [
      ('picked from the library on Android', '$_uuid/IMG_0001.jpg'),
      ('taken with the camera on Android', '${_uuid}8839472651.jpg'),
      ('picked on iOS', 'image_picker_5F1B7C3A-AB12.jpg'),
      ('opened by the editor on Android', 'image_picker123456jpg'),
      ('cropped on Android', 'image_cropper_1700000000000.jpg'),
      ('cropped on iOS', 'image_cropper_5F1B7C3A-AB12.jpg'),
    ]) {
      test('deletes a photo $kind', () async {
        write(temporary, name);

        await delete();

        expect(left(), isEmpty);
        expect(temporary.listSync(), isEmpty);
      });
    }

    test('leaves everything else', () async {
      const others = [
        'cache/notes.jpg',
        'cache/my_image_picker.jpg',
        'cache/share_plus/image_cropper_1.jpg',
        'cache/$_uuid.txt',
        'cache/${_uuid}123.png',
        'support/$_uuid.jpg',
        'support/image_picker_1.jpg',
        'support/settings.json',
      ];
      for (final path in others) {
        write(device, path);
      }

      await delete();

      expect(left(), [...others]..sort());
    });

    test('looks into the folder the plugins use on iOS', () async {
      write(systemTemporary, 'image_picker_5F1B7C3A-AB12.jpg');
      write(systemTemporary, 'image_cropper_5F1B7C3A-AB12.jpg');
      write(systemTemporary, 'other.jpg');

      await delete(platform: TargetPlatform.iOS);

      expect(left(), ['tmp/other.jpg']);
    });

    test('stays out of that folder on Android', () async {
      write(systemTemporary, 'image_picker_1.jpg');

      await delete();

      expect(left(), ['tmp/image_picker_1.jpg']);
    });

    /// Makes the temporary folder list [first] before the files that are in
    /// it.
    Directory Function(String path) listing(File first) {
      final entries = [first, ...temporary.listSync()];
      final folder = _MockDirectory();
      when(
        () => folder.list(followLinks: false),
      ).thenAnswer((_) => Stream.fromIterable(entries));
      return (path) => path == temporary.path
          ? folder
          : Zone.root.run(() => Directory(path));
    }

    test('a photo that is gone already is no failure', () async {
      write(temporary, 'image_picker_1.jpg');
      final gone = File('${temporary.path}/image_picker_0.jpg');

      await delete(createDirectory: listing(gone));

      expect(left(), isEmpty);
    });

    test('a photo that cannot be deleted is reported and does not keep the '
        'others', () async {
      write(temporary, 'image_picker_1.jpg');
      write(support, 'libCachedImageData.db');
      final locked = _MockFile();
      when(
        () => locked.path,
      ).thenReturn('${temporary.path}/image_picker_0.jpg');
      when(() => locked.delete(recursive: true)).thenAnswer(
        (_) async => throw const FileSystemException('denied'),
      );

      await expectLater(
        delete(createDirectory: listing(locked)),
        throwsA(isA<FileSystemException>()),
      );

      expect(left(), isEmpty);
    });

    test('a folder that cannot be read is reported and does not keep the '
        'others', () async {
      write(support, 'libCachedImageData.db');
      temporary.deleteSync();

      await expectLater(delete(), throwsA(isA<FileSystemException>()));

      expect(left(), isEmpty);
    });
  });

  group('clearMemory', () {
    late ImageCache cache;

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      cache = PaintingBinding.instance.imageCache;
      addTearDown(() {
        cache
          ..clear()
          ..clearLiveImages();
      });
    });

    test('drops the pictures that are kept and those on a screen', () async {
      const url = 'https://avatars.test/avatar-1.jpg';
      cache
          .putIfAbsent(
            url,
            () => OneFrameImageStreamCompleter(
              createTestImage().then((image) => ImageInfo(image: image)),
            ),
          )!
          .addListener(ImageStreamListener((info, _) => info.dispose()));
      await pumpEventQueue();
      expect(cache.statusForKey(url).keepAlive, isTrue);
      expect(cache.statusForKey(url).live, isTrue);

      photos.clearMemory();

      expect(cache.statusForKey(url).untracked, isTrue);
      expect(cache.currentSize, 0);
    });

    test('a picture that is still loading is not added afterwards', () async {
      const url = 'https://avatars.test/avatar-2.jpg';
      final answer = Completer<ImageInfo>();
      cache.putIfAbsent(
        url,
        () => OneFrameImageStreamCompleter(answer.future),
      );
      expect(cache.statusForKey(url).pending, isTrue);

      photos.clearMemory();
      answer.complete(ImageInfo(image: await createTestImage()));
      await pumpEventQueue();

      expect(cache.statusForKey(url).untracked, isTrue);
      expect(cache.currentSize, 0);
    });
  });
}
