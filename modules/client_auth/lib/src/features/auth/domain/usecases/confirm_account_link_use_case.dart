import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/phone_verification_events.dart';
import 'package:client_auth/src/features/auth/domain/repositories/phone_verification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Links this Apple / Google identity to the account that owns the
/// verified number and signs in to it (BRQ-01 A12, AC8): the tokens of
/// that account are stored before it returns.
@lazySingleton
class ConfirmAccountLinkUseCase extends UseCase<Unit, String> {
  ConfirmAccountLinkUseCase(this._repository);

  static const _step = 'confirm_link';

  final PhoneVerificationRepository _repository;

  /// [params] is the link token.
  @override
  FutureEither<Unit> call(String params) async {
    final result = await _repository.confirmLink(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(PhoneVerificationUseCaseEvent.failure(_step, failure)),
      ),
      (_) => unawaited(
        Analytics.track(PhoneVerificationUseCaseEvent.success(_step)),
      ),
    );
    return result;
  }
}
