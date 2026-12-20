import 'package:client_profile/src/common/data/datasources/backend_user_reader.dart';
import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';

/// [OwnProfileRemoteDataSource] over HTTP: the name, picture and phone of the
/// current user.
class HttpOwnProfileRemoteDataSource implements OwnProfileRemoteDataSource {
  HttpOwnProfileRemoteDataSource(this._reader);

  final BackendUserReader _reader;

  @override
  Future<ProfileRecord> getOwnProfile() async {
    final user = await _reader.read();
    return user.toProfileRecord(displayNameOverride: _reader.savedDisplayName);
  }
}
