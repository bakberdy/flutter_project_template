import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/features/sign_in_with_browser/data/datasources/browser_authorization_data_source.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/repositories/browser_sign_in_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@LazySingleton(as: BrowserSignInRepository)
class BrowserSignInRepositoryImpl implements BrowserSignInRepository {
  BrowserSignInRepositoryImpl(
    this._authorization,
    this._talker,
    this._tokenStorage,
  );

  final BrowserAuthorizationDataSource _authorization;
  final Talker _talker;
  final TokenStorage _tokenStorage;

  @override
  FutureEither<void> signIn(SignInMode mode) async {
    final source = '$runtimeType.signIn';
    try {
      final tokens = await _authorization.authorize(mode);
      if (!await _saveTokens(tokens)) {
        return Left(UnknownFailure(source: source));
      }
      return const Right(null);
    } on FlutterAppAuthUserCancelledException {
      return Left(BrowserSignInCancelledFailure(source: source));
    } on FlutterAppAuthPlatformException catch (e) {
      // The server's words explain a wrong setup (an unknown client or
      // redirect address); they hold no secret.
      _talker.warning(
        'Browser sign-in failed: ${e.code} ${e.platformErrorDetails.error} '
        '${e.platformErrorDetails.errorDescription}',
      );
      return Left(_appAuthFailure(e, source));
    } on Object catch (error, stackTrace) {
      // A wrong setup, for example a discovery document of another issuer,
      // would otherwise leave no trace.
      _talker.warning('Browser sign-in failed', error, stackTrace);
      // A response that cannot be read throws an error, not an exception.
      return Left(
        error is Exception
            ? await error.toFailure(source: source)
            : InvalidResponseFailure(source: source),
      );
    }
  }

  /// Stores the pair, refresh token first; on any write failure clears
  /// both, so no half-written session is left behind.
  Future<bool> _saveTokens(SessionTokensModel tokens) async {
    try {
      await _tokenStorage.saveRefreshToken(tokens.refreshToken);
      await _tokenStorage.saveAccessToken(tokens.accessToken);
      return true;
    } on Object {
      try {
        await _tokenStorage.clearTokens();
      } on Object {
        // Nothing more to do: the session stays signed out.
      }
      return false;
    }
  }

  Failure _appAuthFailure(FlutterAppAuthPlatformException e, String source) {
    final details = e.platformErrorDetails;
    if (e.code == 'no_browser_available') {
      return NoBrowserFailure(source: source);
    }
    // AppAuth's own errors: a domain and a code on iOS, the type "general"
    // (0) and a code on Android.
    final general =
        details.type == 'org.openid.appauth.general' || details.type == '0';
    if (general && (details.code == '-5' || details.code == '3')) {
      return NoConnectionFailure(source: source);
    }
    if (general && (details.code == '-6' || details.code == '4')) {
      return ServiceUnavailableFailure(source: source);
    }
    if (details.error != null) {
      return BrowserSignInRefusedFailure(source: source);
    }
    return UnknownFailure(source: source);
  }
}
