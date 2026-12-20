// The notification settings use cases on the sample data source.
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_kind_use_case.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

T? ok<T>(Either<Failure, T> result) =>
    result.fold((_) => null, (value) => value);

void main() {
  late SampleNotificationSettingsDataSource source;

  setUp(() async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    source = sl<SampleNotificationSettingsDataSource>();
  });

  Future<List<NotificationSetting>> load() async =>
      ok(await sl<LoadNotificationSettingsUseCase>()(const NoParams()))?.all ??
      [];

  NotificationSetting of(
    List<NotificationSetting> all,
    NotificationKind kind,
  ) => all.firstWhere((setting) => setting.kind == kind);

  test(
    'every kind is listed; system and security cannot be disabled',
    () async {
      final all = await load();
      expect(all.map((s) => s.kind), NotificationKind.values);
      expect(of(all, NotificationKind.system).canDisable, isFalse);
      expect(of(all, NotificationKind.security).canDisable, isFalse);
      expect(of(all, NotificationKind.account).canDisable, isTrue);
    },
  );

  test('the optional and the locked kinds are told apart', () async {
    final list = ok(
      await sl<LoadNotificationSettingsUseCase>()(const NoParams()),
    );
    expect(list?.optional.every((s) => s.canDisable), isTrue);
    expect(
      list?.locked.map((s) => s.kind),
      [NotificationKind.system, NotificationKind.security],
    );
  });

  test('an optional kind is switched off and on', () async {
    final all = await load();
    final setting = of(all, NotificationKind.general);
    final off = ok(
      await sl<SetNotificationKindUseCase>()(
        SetNotificationKindParams(setting: setting, enabled: false),
      ),
    );
    expect(of(off?.all ?? [], NotificationKind.general).enabled, isFalse);
    expect(source.updates, ['general:false']);
  });

  test('a locked kind and an unchanged switch send nothing', () async {
    final all = await load();
    final useCase = sl<SetNotificationKindUseCase>();
    await useCase(
      SetNotificationKindParams(
        setting: of(all, NotificationKind.security),
        enabled: false,
      ),
    );
    await useCase(
      SetNotificationKindParams(
        setting: of(all, NotificationKind.account),
        enabled: true,
      ),
    );
    expect(
      source.calls.calls(SampleNotificationSettingsDataSource.updateOp),
      0,
    );
  });

  test('a failed change is a failure and keeps the kind on', () async {
    final all = await load();
    source.calls.failNextOffline(SampleNotificationSettingsDataSource.updateOp);
    final result = await sl<SetNotificationKindUseCase>()(
      SetNotificationKindParams(
        setting: of(all, NotificationKind.account),
        enabled: false,
      ),
    );
    expect(result.isLeft(), isTrue);
    expect(of(await load(), NotificationKind.account).enabled, isTrue);
  });
}
