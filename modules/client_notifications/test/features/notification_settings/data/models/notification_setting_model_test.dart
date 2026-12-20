import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/data/models/notification_setting_model/notification_setting_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a known kind is read from its code', () {
    final json = {'kind': 'security', 'enabled': true, 'can_disable': false};

    final model = NotificationSettingModel.fromJson(json);

    expect(model.kind, NotificationKind.security);
    expect(model.isKnownKind, isTrue);
    expect(model.toJson(), json);
  });

  test('an unknown kind is marked so the repository drops it', () {
    final model = NotificationSettingModel.fromJson(const {
      'kind': 'promo',
      'enabled': true,
      'can_disable': true,
    });

    expect(model.isKnownKind, isFalse);
  });
}
