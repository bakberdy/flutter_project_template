import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:core/core.dart';

/// A change of the password: the outcome only, never a token.
final class ChangeSignInDetailUseCaseEvent extends AnalyticsEvent {
  const ChangeSignInDetailUseCaseEvent({required super.name, super.properties});

  factory ChangeSignInDetailUseCaseEvent.success(SignInDetail detail) =>
      ChangeSignInDetailUseCaseEvent(
        name: 'auth_change_sign_in_detail_usecase_success',
        properties: {'detail': detail.name},
      );

  factory ChangeSignInDetailUseCaseEvent.failure(
    SignInDetail detail,
    Failure failure,
  ) => ChangeSignInDetailUseCaseEvent(
    name: 'auth_change_sign_in_detail_usecase_failure',
    properties: {
      'detail': detail.name,
      AnalyticsPropertyKeys.failureType: failure.details?.type.name,
      AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
      AnalyticsPropertyKeys.failureSource: failure.source,
    },
  );

  /// The person closed the browser or pressed Cancel.
  factory ChangeSignInDetailUseCaseEvent.closed(SignInDetail detail) =>
      ChangeSignInDetailUseCaseEvent(
        name: 'auth_change_sign_in_detail_usecase_closed',
        properties: {'detail': detail.name},
      );
}
