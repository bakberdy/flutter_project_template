import 'package:client_auth/src/features/app_update/presentation/helpers/maintenance_time_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  // Almaty is UTC+5 all year, without daylight saving (BRQ-01 S9).
  final start = DateTime.utc(2026, 12, 1, 15);
  final sameDayEnd = DateTime.utc(2026, 12, 1, 17);
  final nextDayEnd = DateTime.utc(2026, 12, 2, 2);

  test('shows the time on the Almaty clock', () {
    expect(MaintenanceTimeFormat.time(start, 'en'), '20:00');
    expect(MaintenanceTimeFormat.date(start, 'en'), 'Dec 1');
    expect(MaintenanceTimeFormat.dateTime(start, 'en'), 'Dec 1 20:00');
  });

  test('a window that crosses UTC midnight is judged on the Almaty day', () {
    expect(MaintenanceTimeFormat.sameDay(start, sameDayEnd), isTrue);
    expect(MaintenanceTimeFormat.sameDay(start, nextDayEnd), isFalse);
    // 20:00 UTC is already the next day in Almaty.
    expect(
      MaintenanceTimeFormat.sameDay(
        DateTime.utc(2026, 12, 1, 18),
        DateTime.utc(2026, 12, 1, 20),
      ),
      isFalse,
    );
  });
}
