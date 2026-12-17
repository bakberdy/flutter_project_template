import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';
import 'package:client_profile/src/features/delete_account/domain/repositories/account_deletion_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: AccountDeletionRepository)
class AccountDeletionRepositoryImpl implements AccountDeletionRepository {
  AccountDeletionRepositoryImpl(this._remote);

  final AccountDeletionRemoteDataSource _remote;

  @override
  FutureEither<DeletionPreview> preview() => _run('preview', () async {
    final response = await _remote.preview();
    return DeletionPreview(
      futureOrganizedEvents: response.futureOrganizedEvents,
      notifiedParticipants: response.notifiedParticipants,
      activeJoins: response.activeJoins,
      waitlistEntries: response.waitlistEntries,
      erasureWorkingDays: response.erasureWorkingDays.value,
    );
  });

  @override
  FutureEither<DeletionRequested> request(DeletionReason reason) =>
      _run('request', () async {
        final response = await _remote.request(reason);
        final dueOn = DateTime.tryParse(response.deletionDueOn);
        if (dueOn == null) throw const FormatException('deletion_due_on');
        return DeletionRequested(dueOn: dueOn);
      });

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception && error is! FormatException) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
