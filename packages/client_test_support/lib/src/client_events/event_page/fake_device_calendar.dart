// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_page/domain/entities/calendar_entry.dart';
import 'package:client_events/src/features/event_page/domain/repositories/device_calendar.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart' show DioException;

/// The OS calendar dialog (BRQ-08 S3, A8): it opens nothing, it remembers the
/// entry it was given and answers whether the person saved it.
///
/// The plugin (`add_2_calendar`) is not mocked; the module's own service
/// contract is replaced. Nothing reaches a server of the app (BRQ-08 R6).
class FakeDeviceCalendar implements DeviceCalendar {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const addOp = 'device_calendar.add';

  /// What the dialog answers: saved (true), or closed / access denied (false).
  bool saves = true;

  /// The entries the dialog was opened with, oldest first.
  final List<CalendarEntry> entries = [];

  @override
  FutureEither<bool> add(CalendarEntry entry) async {
    try {
      await FakeCallControl.instance.enter(addOp);
    } on DioException catch (error) {
      return Left(await error.toFailure(source: '$runtimeType.add'));
    }
    entries.add(entry);
    return Right(saves);
  }
}
