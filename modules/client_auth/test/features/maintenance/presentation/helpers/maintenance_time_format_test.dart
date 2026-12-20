import 'package:client_auth/src/features/maintenance/presentation/helpers/maintenance_time_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ru');
  });

  // The expected text is built from the device's own time zone, so the test
  // holds wherever it runs.
  final start = DateTime.utc(2026, 12, 1, 15);
  final local = start.toLocal();

  test('shows the time in the time zone of the device', () {
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour < 12 ? 'AM' : 'PM';
    final time = MaintenanceTimeFormat.time(start, 'en');
    expect(time.replaceAll(RegExp(r'\s'), ' '), '$hour:$minute $period');
    expect(
      MaintenanceTimeFormat.dateTime(start, 'en'),
      '${MaintenanceTimeFormat.date(start, 'en')} '
      '${MaintenanceTimeFormat.time(start, 'en')}',
    );
  });

  test('writes the time the way the interface language does', () {
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    expect(MaintenanceTimeFormat.time(start, 'ru'), '$hour:$minute');
  });

  test('two instants are on the same day when the device says so', () {
    final next = start.add(const Duration(minutes: 30));
    expect(
      MaintenanceTimeFormat.sameDay(start, next),
      start.toLocal().day == next.toLocal().day,
    );
    expect(
      MaintenanceTimeFormat.sameDay(start, start.add(const Duration(days: 2))),
      isFalse,
    );
  });
}
