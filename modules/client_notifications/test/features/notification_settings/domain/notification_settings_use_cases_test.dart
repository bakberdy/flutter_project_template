import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_type_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockSettings extends Mock implements NotificationSettingsRepository {}

class _MockMarketing extends Mock implements MarketingConsentStore {}

const _optional = NotificationSetting(
  key: 'event_reminder',
  enabled: true,
  canDisable: true,
);
const _locked = NotificationSetting(
  key: 'event_cancelled',
  enabled: true,
  canDisable: false,
);

void main() {
  late _MockSettings settings;
  late _MockMarketing marketing;

  setUp(() {
    settings = _MockSettings();
    marketing = _MockMarketing();
  });

  group('LoadNotificationSettingsUseCase', () {
    test('a C5 read failure keeps the switches without the checkbox', () async {
      when(
        () => settings.load(),
      ).thenAnswer((_) async => const Right([_optional]));
      when(() => marketing.read()).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result = await LoadNotificationSettingsUseCase(
        settings,
        marketing,
      )(const NoParams());

      final data = result.getOrElse(() => throw StateError('left'));
      expect(data.settings, [_optional]);
      expect(data.marketing, isNull);
    });

    test('a switches read failure fails the load', () async {
      when(() => settings.load()).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      when(() => marketing.read()).thenAnswer(
        (_) async =>
            const Right(MarketingConsent(granted: true, maxPerWeek: 2)),
      );

      final result = await LoadNotificationSettingsUseCase(
        settings,
        marketing,
      )(const NoParams());

      expect(result.isLeft(), isTrue);
    });
  });

  group('SetNotificationTypeUseCase', () {
    test('an unchanged switch sends nothing', () async {
      final result = await SetNotificationTypeUseCase(settings)(
        const SetNotificationTypeParams(setting: _optional, enabled: true),
      );

      expect(result, const Right<Failure, List<NotificationSetting>?>(null));
      verifyNever(
        () => settings.update(
          key: any(named: 'key'),
          enabled: any(named: 'enabled'),
        ),
      );
    });

    test('a mandatory type is never sent off', () async {
      await SetNotificationTypeUseCase(settings)(
        const SetNotificationTypeParams(setting: _locked, enabled: false),
      );

      verifyNever(
        () => settings.update(
          key: any(named: 'key'),
          enabled: any(named: 'enabled'),
        ),
      );
    });

    test('an optional type is sent off', () async {
      const off = NotificationSetting(
        key: 'event_reminder',
        enabled: false,
        canDisable: true,
      );
      when(
        () => settings.update(key: 'event_reminder', enabled: false),
      ).thenAnswer((_) async => const Right([off]));

      final result = await SetNotificationTypeUseCase(settings)(
        const SetNotificationTypeParams(setting: _optional, enabled: false),
      );

      expect(result.fold((_) => null, (items) => items), [off]);
    });
  });
}
