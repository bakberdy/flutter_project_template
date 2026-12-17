import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Open settings" of the photo-access state (BRQ-02 A20).
@lazySingleton
class OpenAppSettingsUseCase extends UseCase<Unit, NoParams> {
  OpenAppSettingsUseCase(this._opener);

  final AppSettingsOpener _opener;

  @override
  FutureEither<Unit> call(NoParams params) => _opener.open();
}
