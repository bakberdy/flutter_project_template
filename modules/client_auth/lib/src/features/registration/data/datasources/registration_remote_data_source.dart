import 'package:client_auth/src/features/registration/data/api/registration_api.dart';
import 'package:injectable/injectable.dart';

/// The `users_register_user` operation of the generated `/v1` client.
abstract interface class RegistrationRemoteDataSource {
  Future<UserRegistrationResponse> register(UserRegistrationRequest body);
}

@Singleton(as: RegistrationRemoteDataSource)
class RegistrationRemoteDataSourceImpl implements RegistrationRemoteDataSource {
  RegistrationRemoteDataSourceImpl(this._api);

  final RegistrationApi _api;

  @override
  Future<UserRegistrationResponse> register(UserRegistrationRequest body) =>
      _api.users.usersRegisterUser(body: body);
}
