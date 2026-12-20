import 'package:client_profile/src/common/data/datasources/backend_user_reader.dart';
import 'package:client_profile/src/common/data/models/account_record.dart';
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// [UserProfileRemoteDataSource] over HTTP.
///
/// The server has no account status, phone verification or creation date, so
/// the account is active with a verified phone, and the creation date is the
/// epoch (the app shows none). It has no sign-out call either: the local
/// tokens, which the repository removes, are the whole session.
class HttpUserProfileRemoteDataSource implements UserProfileRemoteDataSource {
  HttpUserProfileRemoteDataSource(this._reader);

  final BackendUserReader _reader;

  @override
  Future<AccountRecord> getCurrentUser({ApiCancelToken? cancelToken}) async {
    final user = await _reader.read(cancelToken: cancelToken);
    return AccountRecord(
      userId: user.id.toString(),
      status: UserStatus.active,
      phoneVerified: true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      displayName: _reader.savedDisplayName ?? user.displayName,
    );
  }

  @override
  Future<void> logOut() async => _reader.forget();
}
