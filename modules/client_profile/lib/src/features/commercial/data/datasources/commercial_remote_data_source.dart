import 'package:client_profile/src/features/commercial/data/api/commercial_api.dart';
import 'package:injectable/injectable.dart';

/// The `users_set_commercial_status` operation of the generated client.
abstract interface class CommercialRemoteDataSource {
  Future<void> set({required bool isCommercial});
}

@Singleton(as: CommercialRemoteDataSource)
class CommercialRemoteDataSourceImpl implements CommercialRemoteDataSource {
  CommercialRemoteDataSourceImpl(this._api);

  final CommercialApi _api;

  @override
  Future<void> set({required bool isCommercial}) async {
    await _api.users.usersSetCommercialStatus(
      body: UserCommercialRequest(isCommercial: isCommercial),
    );
  }
}
