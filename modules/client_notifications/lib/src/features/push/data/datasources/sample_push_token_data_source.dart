import 'package:client_notifications/src/features/push/data/datasources/push_token_data_source.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Keeps the registered token in memory, so the app runs without a server. An
/// app replaces it with its own [PushTokenDataSource].
///
/// The switches are in [calls]; the operations are named by the `...Op`
/// constants.
@Singleton(as: PushTokenDataSource)
class SamplePushTokenDataSource
    implements PushTokenDataSource, SampleDataSource {
  static const registerOp = 'push_token.register';
  static const deleteOp = 'push_token.delete';

  /// Delays, holds and failures of the calls.
  final SampleCalls calls = SampleCalls();

  /// The registered token, or null.
  String? token;

  /// The platform, language and permission sent with the token.
  String? platform;
  String? language;
  String? permission;

  @override
  Future<void> register({
    required String token,
    required String platform,
    required String language,
    required String permission,
  }) async {
    await calls.enter(registerOp);
    this.token = token;
    this.platform = platform;
    this.language = language;
    this.permission = permission;
  }

  @override
  Future<void> delete() async {
    await calls.enter(deleteOp);
    token = null;
    platform = null;
    language = null;
    permission = null;
  }
}
