import 'package:client_profile/src/common/data/models/backend_user.dart';
import 'package:core/core.dart';

/// Reads the signed-in person from the server and remembers the display name
/// the person saved.
///
/// The demo server answers a name change but does not keep it, so the saved
/// name is held here and shown instead of the server's one until the app
/// restarts. A server that keeps the change needs no [savedDisplayName].
class BackendUserReader {
  BackendUserReader(this._client);

  /// A client with a session: the answer belongs to the signed-in person.
  final ApiClient _client;

  /// The name saved in this run, or null when none was.
  String? savedDisplayName;

  /// `GET /auth/me`. Throws an [ApiException] when the request fails (status
  /// 401 when the session is gone) and a [FormatException] when the answer
  /// cannot be read.
  Future<BackendUser> read({ApiCancelToken? cancelToken}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/auth/me',
      cancelToken: cancelToken,
    );
    final body = response.data;
    if (body == null) {
      throw const FormatException('The current user has no body.');
    }
    return BackendUser.fromJson(body);
  }

  /// Forgets the saved name when the person signs out.
  void forget() {
    savedDisplayName = null;
  }
}
