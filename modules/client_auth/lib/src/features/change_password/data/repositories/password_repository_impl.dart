import 'dart:async';

import 'package:client_auth/src/common/data/datasources/browser_authorization_data_source.dart';
import 'package:client_auth/src/common/data/models/password_page_answer_model/password_page_answer_model.dart';
import 'package:client_auth/src/common/data/models/token_claims_model/token_claims_model.dart';
import 'package:client_auth/src/common/data/support/browser_failure_support.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_password/domain/failures/change_password_failure.dart';
import 'package:client_auth/src/features/change_password/domain/repositories/password_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PasswordRepository)
class PasswordRepositoryImpl implements PasswordRepository {
  PasswordRepositoryImpl(
    this._authorization,
    this._failures,
    this._tokenStorage,
    this._sessionLock,
  );

  final BrowserAuthorizationDataSource _authorization;
  final BrowserFailureSupport _failures;
  final TokenStorage _tokenStorage;
  final Lock _sessionLock;

  @override
  FutureEither<void> change({required String userId}) async {
    final source = '$runtimeType.change';
    final PasswordPageAnswerModel answer;
    try {
      answer = await _authorization.openPasswordPage();
    } on Object catch (error, stackTrace) {
      return Left(await _failures.failureOf(error, stackTrace, source: source));
    }
    // The lock starts here, not when the browser opens: a page may stay open
    // for as long as the person likes, and requests go on meanwhile.
    final sameAccount = await _sessionLock.synchronized(
      () => _takeSession(answer, userId: userId),
    );
    return switch (answer.outcome) {
      PasswordPageOutcome.success when sameAccount => const Right(null),
      PasswordPageOutcome.success => Left(
        AnotherAccountChangedFailure(source: source),
      ),
      PasswordPageOutcome.cancelled => Left(
        BrowserSignInCancelledFailure(source: source),
      ),
      PasswordPageOutcome.error => Left(
        PasswordNotChangedFailure(source: source),
      ),
    };
  }

  /// Puts the session of [answer] in the place of the stored one, which the
  /// change may have ended. Returns whether it is of the account [userId]:
  /// the session of another account is never kept.
  ///
  /// The page has done its work by now, so a failure here goes to the log and
  /// is not the outcome of the change. The stored session then stays, and the
  /// next request shows whether it still works.
  Future<bool> _takeSession(
    PasswordPageAnswerModel answer, {
    required String userId,
  }) async {
    try {
      final session = await _authorization.exchange(answer);
      final stored = await _tokenStorage.getRefreshToken();
      // Without a stored session the person signed out while the browser was
      // open: that stays so.
      if (session.userId != userId || stored == null) {
        unawaited(_endSession(session.refreshToken));
        return session.userId == userId;
      }
      // A write that fails clears nothing: both pairs are of this account,
      // and any mix of them can still be renewed.
      await _tokenStorage.saveRefreshToken(session.refreshToken);
      await _tokenStorage.saveAccessToken(session.accessToken);
      final storedId = TokenClaimsModel.tryParse(stored)?.sid;
      final newId = session.sessionId;
      // The browser may hand out the session the app already has: ending that
      // one would sign the person out.
      if (storedId != null && newId != null && storedId != newId) {
        unawaited(_endSession(stored));
      }
    } on Object catch (error, stackTrace) {
      _failures.log(
        'The session of a changed account was not taken over',
        error,
        stackTrace,
      );
    }
    return true;
  }

  /// Ends a session the app does not use, so that the account does not list
  /// this device twice. Nothing waits for it and nothing depends on it.
  Future<void> _endSession(String refreshToken) async {
    try {
      await _authorization.endSession(refreshToken);
    } on Object catch (error, stackTrace) {
      _failures.log('An unused session was not ended', error, stackTrace);
    }
  }
}
