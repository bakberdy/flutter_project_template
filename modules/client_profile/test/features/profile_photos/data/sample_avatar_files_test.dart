import 'dart:io';

import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

/// The picture a person uploads to the sample backend of a development build.
void main() {
  final picture = List.generate(2048, (index) => index % 256);
  late ProfilePhotosRemoteDataSource photos;
  late OwnProfileRemoteDataSource profile;

  setUp(() {
    final sl = GetIt.asNewInstance();
    registerSampleBackend(sl);
    photos = sl<ProfilePhotosRemoteDataSource>();
    profile = sl<OwnProfileRemoteDataSource>();
    addTearDown(photos.removeAvatar);
  });

  /// Uploads the picture and returns the address the profile then has.
  Future<String> upload() async {
    await photos.uploadAvatar(
      file: AppPickedFile(bytes: picture, filename: 'a.jpg', sourcePath: ''),
      onProgress: (_) {},
    );
    return (await profile.getOwnProfile()).avatarUrl ?? fail('No picture.');
  }

  /// The status and the body the server answers for [address].
  Future<(int, List<int>)> get(Uri address) async {
    final client = HttpClient()..findProxy = null;
    addTearDown(() => client.close(force: true));
    final response = await (await client.getUrl(address)).close();
    return (
      response.statusCode,
      await response.expand((part) => part).toList(),
    );
  }

  test('is served at an address only a development build loads', () async {
    final address = await upload();

    final (status, body) = await get(Uri.parse(address));
    expect(status, HttpStatus.ok);
    expect(body, picture);
    for (final isDevelopment in const [false, true]) {
      expect(
        resolveMediaUrl(address, isDevelopment: isDevelopment),
        isDevelopment ? address : isNull,
      );
    }
  });

  test('is not served without its name', () async {
    final address = Uri.parse(await upload());

    final (status, body) = await get(address.replace(path: '/'));
    expect(status, HttpStatus.notFound);
    expect(body, isEmpty);
  });

  test('gets a new address when it is replaced', () async {
    expect(await upload(), isNot(await upload()));
  });

  test('is no longer served once it is removed', () async {
    final address = Uri.parse(await upload());
    await photos.removeAvatar();

    await expectLater(get(address), throwsA(isA<SocketException>()));
  });
}
