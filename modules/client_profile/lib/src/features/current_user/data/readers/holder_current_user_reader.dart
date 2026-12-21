import 'package:client_profile/src/features/current_user/domain/repositories/current_user_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the signed-in user's id and name from the [CurrentUserRepository].
@LazySingleton(as: CurrentUserReader)
class HolderCurrentUserReader implements CurrentUserReader {
  const HolderCurrentUserReader(this._users);

  final CurrentUserRepository _users;

  @override
  String? get userId => _users.state.user?.id;

  @override
  String? get displayName => _users.state.user?.displayName;
}
