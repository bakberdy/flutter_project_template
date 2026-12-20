import 'package:client_profile/src/common/data/datasources/backend_user_reader.dart';
import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:core/core.dart';

/// [ProfileEditorRemoteDataSource] over HTTP: reads the current user and
/// saves the name with `PUT /users/{id}`.
///
/// The server has one first and one last name: the display name is split at
/// its first space, the rest is the last name.
class HttpProfileEditorRemoteDataSource
    implements ProfileEditorRemoteDataSource {
  HttpProfileEditorRemoteDataSource(this._client, this._reader);

  final ApiClient _client;
  final BackendUserReader _reader;

  @override
  Future<ProfileRecord> getOwnProfile() async {
    final user = await _reader.read();
    return user.toProfileRecord(displayNameOverride: _reader.savedDisplayName);
  }

  @override
  Future<ProfileRecord> updateDisplayName(String displayName) async {
    final user = await _reader.read();
    final space = displayName.indexOf(' ');
    final firstName = space < 0 ? displayName : displayName.substring(0, space);
    final lastName = space < 0 ? '' : displayName.substring(space + 1).trim();
    await _client.put<Map<String, dynamic>>(
      '/users/${user.id}',
      data: {'firstName': firstName, 'lastName': lastName},
    );
    _reader.savedDisplayName = displayName;
    return user.toProfileRecord(displayNameOverride: displayName);
  }
}
