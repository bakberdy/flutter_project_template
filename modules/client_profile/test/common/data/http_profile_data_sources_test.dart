import 'package:client_profile/src/common/data/datasources/backend_user_reader.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/http_own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile/data/datasources/http_user_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/http_profile_editor_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockApiClient extends Mock implements ApiClient {}

const _me = <String, dynamic>{
  'id': 7,
  'firstName': 'Emily',
  'lastName': 'Johnson',
  'image': 'https://img.example/emily.png',
  'phone': '+81 965-431-3024',
};

ApiResponse<Map<String, dynamic>> _ok(Map<String, dynamic> data) =>
    ApiResponse<Map<String, dynamic>>(statusCode: 200, data: data);

void main() {
  late _MockApiClient client;
  late BackendUserReader reader;

  setUp(() {
    client = _MockApiClient();
    reader = BackendUserReader(client);
    when(
      () => client.get<Map<String, dynamic>>(
        '/auth/me',
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => _ok(_me));
  });

  group('HttpOwnProfileRemoteDataSource', () {
    test('reads the name, the picture and the phone of the user', () async {
      final profile = await HttpOwnProfileRemoteDataSource(
        reader,
      ).getOwnProfile();

      expect(profile.displayName, 'Emily Johnson');
      expect(profile.avatarUrl, 'https://img.example/emily.png');
      expect(profile.phoneNumber, '+81 965-431-3024');
      expect(profile.linkedProvider, isNull);
    });

    test('an answer without a name is a format error', () async {
      when(
        () => client.get<Map<String, dynamic>>(
          '/auth/me',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => _ok({'id': 7}));

      await expectLater(
        HttpOwnProfileRemoteDataSource(reader).getOwnProfile(),
        throwsFormatException,
      );
    });
  });

  group('HttpUserProfileRemoteDataSource', () {
    test('the user is an active account with a verified phone', () async {
      final account = await HttpUserProfileRemoteDataSource(
        reader,
      ).getCurrentUser();

      expect(account.userId, '7');
      expect(account.status, UserStatus.active);
      expect(account.phoneVerified, isTrue);
      expect(account.displayName, 'Emily Johnson');
    });

    test('logging out forgets the saved name and calls no server', () async {
      reader.savedDisplayName = 'Saved Name';

      await HttpUserProfileRemoteDataSource(reader).logOut();

      expect(reader.savedDisplayName, isNull);
      verifyNever(() => client.post<dynamic>(any()));
    });
  });

  group('HttpProfileEditorRemoteDataSource', () {
    late HttpProfileEditorRemoteDataSource editor;

    setUp(() {
      editor = HttpProfileEditorRemoteDataSource(client, reader);
      when(
        () => client.put<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => _ok(_me));
    });

    test('splits the name at the first space and puts it', () async {
      final saved = await editor.updateDisplayName('Anna Maria Stone');

      verify(
        () => client.put<Map<String, dynamic>>(
          '/users/7',
          data: {'firstName': 'Anna', 'lastName': 'Maria Stone'},
        ),
      ).called(1);
      expect(saved.displayName, 'Anna Maria Stone');
    });

    test('a one-word name has an empty last name', () async {
      await editor.updateDisplayName('Anna');

      verify(
        () => client.put<Map<String, dynamic>>(
          '/users/7',
          data: {'firstName': 'Anna', 'lastName': ''},
        ),
      ).called(1);
    });

    test('the saved name is shown by every source afterwards', () async {
      await editor.updateDisplayName('Anna Stone');

      final own = await HttpOwnProfileRemoteDataSource(reader).getOwnProfile();
      final account = await HttpUserProfileRemoteDataSource(
        reader,
      ).getCurrentUser();
      final loaded = await editor.getOwnProfile();

      expect(own.displayName, 'Anna Stone');
      expect(account.displayName, 'Anna Stone');
      expect(loaded.displayName, 'Anna Stone');
    });
  });
}
