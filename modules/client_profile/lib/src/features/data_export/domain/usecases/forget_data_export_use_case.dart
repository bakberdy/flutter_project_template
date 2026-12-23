import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Forgets the data export remembered on the device. The app calls it when
/// nobody is signed in any more, when another user takes over and when an
/// account deletion is requested.
@lazySingleton
class ForgetDataExportUseCase extends UseCase<void, NoParams> {
  ForgetDataExportUseCase(this._repository);

  final DataExportRepository _repository;

  @override
  FutureEither<void> call(NoParams params) => _repository.forget();
}
