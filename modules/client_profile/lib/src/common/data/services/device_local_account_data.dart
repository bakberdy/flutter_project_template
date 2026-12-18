import 'package:client_profile/src/common/domain/data_export_id_store.dart';
import 'package:client_profile/src/common/domain/local_account_data.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Clears the tokens, the held restriction and the remembered data export
/// of the account from this device.
@Singleton(as: LocalAccountData)
class DeviceLocalAccountData implements LocalAccountData {
  DeviceLocalAccountData(this._tokens, this._restrictions, this._exportId);

  final TokenStorage _tokens;
  final AccountRestrictionHolder _restrictions;
  final DataExportIdStore _exportId;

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
