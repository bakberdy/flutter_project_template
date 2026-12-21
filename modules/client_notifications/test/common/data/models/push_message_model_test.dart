import 'package:client_notifications/src/common/data/models/push_message_model/push_message_model.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the flat push values', () {
    final model = PushMessageModel.fromJson(const {
      'notification_id': 'n-1',
      'kind': 'account',
      'target_type': 'profile',
      'target_value': '42',
      'title': 'Title',
      'body': 'Body',
    });

    expect(model.notificationId, 'n-1');
    expect(model.kind, NotificationKind.account);
    expect(
      model.target,
      const NotificationTarget(type: 'profile', value: '42'),
    );
    expect(model.title, 'Title');
    expect(model.body, 'Body');
  });

  test('a push without values is a general one that leads nowhere', () {
    final model = PushMessageModel.fromJson(const {'target_type': ''});

    expect(model.notificationId, isNull);
    expect(model.kind, NotificationKind.general);
    expect(model.target, isNull);
    expect(model.title, isEmpty);
    expect(model.body, isEmpty);
  });

  test('an unknown kind reads as general', () {
    final model = PushMessageModel.fromJson(const {'kind': 'promo'});

    expect(model.kind, NotificationKind.general);
  });

  test('writes the keys it reads', () {
    const json = {
      'notification_id': 'n-1',
      'kind': 'security',
      'target_type': 'profile',
      'target_value': null,
      'title': 'Title',
      'body': 'Body',
    };

    expect(PushMessageModel.fromJson(json).toJson(), json);
  });
}
