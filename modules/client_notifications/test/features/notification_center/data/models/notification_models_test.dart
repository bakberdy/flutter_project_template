import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/data/models/notification_model/notification_model.dart';
import 'package:client_notifications/src/features/notification_center/data/models/notification_page_model/notification_page_model.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = {
    'id': 'n1',
    'kind': 'security',
    'title': 'New sign-in',
    'message': 'From a new device',
    'created_at': '2026-03-01T10:00:00.000Z',
    'is_read': true,
    'target': {'type': 'notification_settings', 'value': null},
  };

  test('a notification reads the kind and the target', () {
    final model = NotificationModel.fromJson(json);

    expect(model.kind, NotificationKind.security);
    expect(
      model.target?.props,
      const NotificationTarget(
        type: NotificationTarget.notificationSettings,
      ).props,
    );
    expect(model.toJson(), json);
  });

  test('an unknown kind reads as general and a missing target as none', () {
    final model = NotificationModel.fromJson(
      {
        ...json,
        'kind': 'promo',
        'target': null,
      }..remove('is_read'),
    );

    expect(model.kind, NotificationKind.general);
    expect(model.target, isNull);
    expect(model.isRead, isFalse);
  });

  test('fromEntity keeps every field', () {
    final entity = AppNotification(
      id: 'n2',
      kind: NotificationKind.account,
      title: 'Profile',
      message: 'Updated',
      createdAt: DateTime.utc(2026, 3, 2),
      isRead: false,
    );

    expect(NotificationModel.fromEntity(entity).props, entity.props);
  });

  test('a page reads its items and cursor', () {
    final page = NotificationPageModel.fromJson({
      'items': [json],
      'next_cursor': '20',
    });

    expect(page.items.single.id, 'n1');
    expect(page.nextCursor, '20');
    expect(page.toJson(), {
      'next_cursor': '20',
      'items': [json],
    });
  });
}
