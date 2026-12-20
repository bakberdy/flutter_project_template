import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';

/// Whether a copy can be requested now: when none was requested, or when the
/// last one expired and its cooldown passed.
@lazySingleton
class CanRequestDataExportUseCase {
  bool call(DataExport? export) =>
      export == null || export.canRequestAgain(clock.now());
}
