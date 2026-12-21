import 'package:client_profile/src/common/domain/repositories/data_export_id_repository.dart';
import 'package:client_profile/src/common/domain/repositories/local_account_data_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Clears the tokens, the held restriction and the remembered data export
/// of the account from this device.
@Singleton(as: LocalAccountDataRepository)
class DeviceLocalAccountDataRepository implements LocalAccountDataRepository {
  DeviceLocalAccountDataRepository(
    this._tokens,
    this._restrictions,
    this._exportId,
  );

  final TokenStorage _tokens;
  final AccountRestrictionRepository _restrictions;
  final DataExportIdRepository _exportId;

  @override
  FutureEither<Unit> clear() async {
    try {
      await _tokens.clearTokens();
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.clear'));
    }
    _restrictions.clear();
    return _exportId.clear();
  }
}
