import 'package:client_profile/src/features/data_export/data/api/data_export_api.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: DataExportRepository)
class DataExportRepositoryImpl implements DataExportRepository {
  DataExportRepositoryImpl(this._remote, this._store);

  final DataExportRemoteDataSource _remote;
  final DataExportIdStore _store;

  @override
  FutureEither<DataExport?> current() async {
    final stored = await _store.read();
    final failure = stored.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return Left(failure);
    final id = stored.getOrElse(() => null);
    return id == null ? const Right(null) : _read(id);
  }

  FutureEither<DataExport?> _read(String id) => _run('current', () async {
    try {
      return (await _remote.get(id)).toEntity();
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(source: '$runtimeType.current');
        // `DATA_EXPORT_NOT_FOUND`: the server no longer knows it. A store
        // that cannot forget it asks again next time.
        if (failure.details?.errorCode == 'DATA_EXPORT_NOT_FOUND') {
          await _store.clear();
          return null;
        }
      }
      rethrow;
    }
  });

  @override
  FutureEither<DataExport> request() async {
    final requested = await _run(
      'request',
      () async => (await _remote.request()).toEntity(),
    );
    return requested.fold(
      (failure) => Future.value(Left(failure)),
      (export) async => (await _store.write(export.id)).map((_) => export),
    );
  }

  @override
  FutureEither<Uri> downloadLink(String exportId) => _run('download', () async {
    final link = Uri.tryParse((await _remote.download(exportId)).url);
    if (link == null || !link.hasScheme) {
      throw const FormatException('download url');
    }
    return link;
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

extension on UserDataExportResponse {
  DataExport toEntity() => DataExport(
    id: exportId,
    status: switch (status) {
      UserDataExportStatus.preparing => DataExportStatus.preparing,
      UserDataExportStatus.ready => DataExportStatus.ready,
      UserDataExportStatus.expired => DataExportStatus.expired,
    },
    requestedAt: requestedAt,
    dueOn: DateTime.parse(dueOn),
    nextRequestAvailableAt: nextRequestAvailableAt,
    readyAt: readyAt,
    linkExpiresAt: linkExpiresAt,
  );
}
