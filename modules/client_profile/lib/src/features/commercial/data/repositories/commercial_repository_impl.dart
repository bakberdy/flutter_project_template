import 'package:client_profile/src/features/commercial/data/datasources/commercial_remote_data_source.dart';
import 'package:client_profile/src/features/commercial/domain/failures/commercial_set_by_moderator_failure.dart';
import 'package:client_profile/src/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: CommercialRepository)
class CommercialRepositoryImpl implements CommercialRepository {
  CommercialRepositoryImpl(this._remote);

  final CommercialRemoteDataSource _remote;

  @override
  FutureEither<Unit> set({required bool isCommercial}) async {
    try {
      await _remote.set(isCommercial: isCommercial);
      return const Right(unit);
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(source: '$runtimeType.set');
        final details = failure.details;
        // By `details.error_code`, never by message text.
        if (failure is BackendFailure &&
            details?.errorCode == 'COMMERCIAL_SET_BY_MODERATOR') {
          return Left(
            CommercialSetByModeratorFailure(
              source: failure.source,
              details: details,
            ),
          );
        }
        return Left(failure);
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.set'));
    }
  }
}
