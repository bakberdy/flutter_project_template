import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/can_request_data_export_use_case.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/export_fixtures.dart';

void main() {
  final canRequest = CanRequestDataExportUseCase();
  final expired = exportOf(DataExportStatus.expired);

  Future<bool?> at(DateTime now, DataExport? export) async {
    final result = await withClock(
      Clock.fixed(now),
      () => canRequest(export),
    );
    return result.toOption().toNullable();
  }

  test('with no export a copy can be requested', () async {
    expect(await at(DateTime.utc(2026, 11, 29, 12), null), isTrue);
  });

  test('an expired copy waits 24 h before a new request', () async {
    expect(await at(DateTime.utc(2026, 11, 29, 20), expired), isFalse);
    expect(await at(DateTime.utc(2026, 12, 10), expired), isTrue);
  });

  test('a copy that is preparing or ready takes no new request', () async {
    final now = DateTime.utc(2026, 12, 10);
    expect(await at(now, exportOf(DataExportStatus.preparing)), isFalse);
    expect(await at(now, exportOf(DataExportStatus.ready)), isFalse);
  });
}
