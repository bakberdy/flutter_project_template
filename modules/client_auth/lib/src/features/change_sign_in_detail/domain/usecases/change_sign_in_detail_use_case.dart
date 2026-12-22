import 'dart:async';

import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/analytics/change_sign_in_detail_events.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/repositories/sign_in_detail_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// What is changed, and for whom.
class ChangeSignInDetailParams extends Equatable {
  const ChangeSignInDetailParams({required this.detail, required this.userId});

  final SignInDetail detail;

  /// The account the app shows, null for a guest.
  final String? userId;

  @override
  List<Object?> get props => [detail, userId];
}

/// "Change password" or "Change e-mail address" of the signed-in person, on
/// the provider's page in the browser.
@lazySingleton
class ChangeSignInDetailUseCase
    extends UseCase<void, ChangeSignInDetailParams> {
  ChangeSignInDetailUseCase(this._repository);

  final SignInDetailRepository _repository;

  @override
  FutureEither<void> call(ChangeSignInDetailParams params) async {
    final ChangeSignInDetailParams(:detail, :userId) = params;
    // Without the account there is nothing to compare the one of the browser
    // with, so the browser stays closed.
    final result = userId == null
        ? Left<Failure, void>(UnauthorizedFailure(source: '$runtimeType'))
        : await _repository.change(detail, userId: userId);
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => failure is BrowserSignInCancelledFailure
              ? ChangeSignInDetailUseCaseEvent.closed(detail)
              : ChangeSignInDetailUseCaseEvent.failure(detail, failure),
          (_) => ChangeSignInDetailUseCaseEvent.success(detail),
        ),
      ),
    );
    return result;
  }
}
