import 'package:app_settings/app_settings.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: AppSettingsOpener)
class AppSettingsOpenerImpl implements AppSettingsOpener {
  const AppSettingsOpenerImpl();

  @override
  FutureEither<Unit> open() async {
    try {
      await AppSettings.openAppSettings();
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.open'));
    }
  }
}
