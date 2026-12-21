import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification _at(String id, DateTime createdAt) => AppNotification(
  id: id,
  kind: NotificationKind.general,
  title: 't',
  message: 'm',
  createdAt: createdAt,
  isRead: false,
);

void main() {
  final now = DateTime(2026, 12, 20, 9);
  final morning = _at('a', DateTime(2026, 12, 20, 0, 5));
  final lastNight = _at('b', DateTime(2026, 12, 19, 23, 55));
  final list = NotificationList(items: [morning, lastNight]);

  test('Today holds the items of the day of now', () {
    expect(list.today(now), [morning]);
  });

  test('Earlier holds the items of the days before', () {
    expect(list.earlier(now), [lastNight]);
  });

  test('a day is the calendar day in the device time zone', () {
    expect(morning.isFromDayOf(now), isTrue);
    expect(lastNight.isFromDayOf(now), isFalse);
  });
}
