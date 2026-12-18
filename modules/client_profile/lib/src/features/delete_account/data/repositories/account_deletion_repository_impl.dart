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
    final record = await _remote.preview();
    return DeletionPreview(erasureDays: record.erasureDays);
  });

  @override
  FutureEither<DeletionRequested> request(DeletionReason reason) =>
      _run('request', () async {
        final record = await _remote.request(reason);
        return DeletionRequested(dueOn: record.dueOn);
      });

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception && error is! FormatException) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      // An answer the data source could not read is an error, not an
      // exception.
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
