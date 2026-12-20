import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:client_profile/src/features/sessions/domain/repositories/sessions_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' hide id;
import 'package:injectable/injectable.dart';

@Singleton(as: SessionsRepository)
class SessionsRepositoryImpl implements SessionsRepository {
  SessionsRepositoryImpl(this._remote);

  final SessionsRemoteDataSource _remote;

  @override
  FutureEither<List<DeviceSession>> list() => _run('list', () async {
    final sessions = await _remote.list();
    return <DeviceSession>[...sessions]
      ..sort((a, b) => b.lastActiveAt.compareTo(a.lastActiveAt));
  });

  @override
  FutureEither<Unit> revoke(String sessionId) => _run('revoke', () async {
    await _remote.revoke(sessionId);
    return unit;
  });

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      // An answer the data source could not read is an error, not an
      // exception.
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
