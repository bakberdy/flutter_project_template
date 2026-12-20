import 'package:client_profile/src/features/current_user/domain/contracts/current_user_holder.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the signed-in user's id and name from the [CurrentUserHolder].
@LazySingleton(as: CurrentUserReader)
class HolderCurrentUserReader implements CurrentUserReader {
  const HolderCurrentUserReader(this._holder);

  final CurrentUserHolder _holder;

  @override
  String? get userId => _holder.state.user?.id;

  @override
  String? get displayName => _holder.state.user?.displayName;
}
