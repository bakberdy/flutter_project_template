import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/account_restriction.dart';

/// What a report of the API layer says about the restriction of the account:
/// null for a pending deletion, which has none.
@lazySingleton
class ReadAccountRestrictionUseCase
    extends UseCase<AccountRestriction?, AccountStateReport> {
  @override
  FutureEither<AccountRestriction?> call(AccountStateReport params) async =>
      Right(switch (params) {
        AccountRestrictionReport() => AccountRestriction.reported(params),
        AccountDeletionPendingReport() => null,
      });
}
