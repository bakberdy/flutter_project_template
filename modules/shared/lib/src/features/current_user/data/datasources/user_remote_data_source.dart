import 'package:core/core.dart';
import 'package:shared/src/features/current_user/data/models/account_model/account_model.dart';

/// The signed-in account and signing out of it.
abstract interface class UserRemoteDataSource {
  /// The account of the current session: its status and, when known, its
  /// name. Throws an `ApiException` when the request fails, with status 401
  /// when the session is gone. A restricted account still gets its record,
  /// with the status `suspended` or `banned`.
  Future<AccountModel> getCurrentUser({ApiCancelToken? cancelToken});

  /// Ends the session of this device on the service with its [refreshToken].
  /// The caller removes the local tokens whatever this does, so a failure only
  /// means the service still lists the session. No renewal can run meanwhile,
  /// so send it with the public client. Must not report a session end to the
  /// app: the person is leaving anyway.
  Future<void> logOut({required String refreshToken});
}
