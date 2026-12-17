import 'package:core/core.dart';

/// Failures only, with type and source: never a count, a date or a reason
/// (BRQ-14 anonymous analytics).
final class AccountDeletionUseCaseEvent extends AnalyticsEvent {
  const AccountDeletionUseCaseEvent({required super.name, super.properties});

  factory AccountDeletionUseCaseEvent.failure(
    String operation,
    Failure failure,
  ) => AccountDeletionUseCaseEvent(
    name: 'account_deletion_${operation}_failure',
    properties: {
      AnalyticsPropertyKeys.failureType: failure.details?.type.name,
      AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
      AnalyticsPropertyKeys.failureSource: failure.source,
    },
  );
}
