import 'package:client_profile/src/common/data/datasources/data_export_id_local_data_source.dart';
import 'package:client_profile/src/features/delete_account/domain/repositories/local_account_data_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Clears the tokens and the remembered data export of the account from this
/// device.
@Singleton(as: LocalAccountDataRepository)
class LocalAccountDataRepositoryImpl implements LocalAccountDataRepository {
  const LocalAccountDataRepositoryImpl(
    this._tokens,
    this._exportId,
    this._sessionLock,
  );

  final TokenStorage _tokens;
  final DataExportIdLocalDataSource _exportId;

  /// A token renewal that still runs must not save its pair afterwards.
  final Lock _sessionLock;

  @override
  FutureEither<Unit> clear() async {
    try {
      await _sessionLock.synchronized(_tokens.clearTokens);
      await _exportId.clear();
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.clear'));
    }
  }
}
