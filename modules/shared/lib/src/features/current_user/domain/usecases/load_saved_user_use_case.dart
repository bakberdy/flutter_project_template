import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';

/// Reads the user the last load saved on the device, so the first route is
/// decided with it.
@lazySingleton
class LoadSavedUserUseCase extends UseCase<User?, NoParams> {
  LoadSavedUserUseCase(this._users);

  final UserRepository _users;

  @override
  FutureEither<User?> call(NoParams params) => _users.savedUser();
}
