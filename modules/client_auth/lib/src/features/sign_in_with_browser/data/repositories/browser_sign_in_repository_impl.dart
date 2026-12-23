import 'package:client_auth/src/common/data/datasources/browser_authorization_data_source.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/common/data/support/browser_failure_support.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/repositories/browser_sign_in_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@LazySingleton(as: BrowserSignInRepository)
class BrowserSignInRepositoryImpl implements BrowserSignInRepository {
  BrowserSignInRepositoryImpl(
    this._authorization,
    this._failures,
    this._tokenStorage,
    this._sessionLock,
  );

  final BrowserAuthorizationDataSource _authorization;
  final BrowserFailureSupport _failures;
  final TokenStorage _tokenStorage;

  /// A renewal of the old session must not write into the new pair.
  final Lock _sessionLock;

  @override
  FutureEither<void> signIn(SignInMode mode) async {
    final source = '$runtimeType.signIn';
    try {
      final tokens = await _authorization.authorize(mode);
      if (!await _sessionLock.synchronized(() => _saveTokens(tokens))) {
        return Left(UnknownFailure(source: source));
      }
      return const Right(null);
    } on Object catch (error, stackTrace) {
      return Left(await _failures.failureOf(error, stackTrace, source: source));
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
}
