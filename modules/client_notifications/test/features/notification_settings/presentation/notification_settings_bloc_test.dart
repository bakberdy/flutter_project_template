import 'dart:async';

import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting_list.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_kind_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadNotificationSettingsUseCase {}

class _MockSet extends Mock implements SetNotificationKindUseCase {}

const _general = NotificationSetting(
  kind: NotificationKind.general,
  enabled: true,
  canDisable: true,
);
const _generalOff = NotificationSetting(
  kind: NotificationKind.general,
  enabled: false,
  canDisable: true,
);
const _failure = NoConnectionFailure(source: 't');

void main() {
  late _MockLoad load;
  late _MockSet setKind;
  late NotificationSettingsBloc bloc;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const SetNotificationKindParams(setting: _general, enabled: false),
    );
  });

  setUp(() {
    load = _MockLoad();
    setKind = _MockSet();
    when(
      () => load(any()),
    ).thenAnswer((_) async => const Right(NotificationSettingList([_general])));
    bloc = NotificationSettingsBloc(load, setKind);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('started loads the settings', () async {
    bloc.add(const NotificationSettingsStarted());
    await settle();

    expect(bloc.state.status.isSuccess, isTrue);
    expect(bloc.state.settings, const NotificationSettingList([_general]));
  });

  test('a retry keeps the failure while Retry loads', () async {
    when(() => load(any())).thenAnswer((_) async => const Left(_failure));
    bloc.add(const NotificationSettingsStarted());
    await settle();
    expect(bloc.state.status, const StateStatus.error(_failure));

    final pending = Completer<Either<Failure, NotificationSettingList>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    bloc.add(const NotificationSettingsRetried());
    await settle();
    expect(bloc.state.status, const StateStatus.error(_failure));
    expect(bloc.state.retryButton, ButtonStatus.loading);

    pending.complete(const Right(NotificationSettingList([_general])));
    await settle();
    expect(bloc.state.status.isSuccess, isTrue);
    expect(bloc.state.retryButton, ButtonStatus.enabled);
  });

  test('a switch loads while its change is saved', () async {
    final pending = Completer<Either<Failure, NotificationSettingList>>();
    when(() => setKind(any())).thenAnswer((_) => pending.future);
    bloc.add(const NotificationSettingsStarted());
    await settle();

    bloc.add(const NotificationKindToggled(_general, enabled: false));
    await settle();
    expect(
      bloc.state.toggleButtons[NotificationKind.general],
      ButtonStatus.loading,
    );

    pending.complete(const Right(NotificationSettingList([_generalOff])));
    await settle();
    expect(bloc.state.toggleButtons, {
      NotificationKind.general: ButtonStatus.enabled,
    });
    expect(bloc.state.settings, const NotificationSettingList([_generalOff]));
  });

  test('a failed change keeps the value and is shown once', () async {
    when(() => setKind(any())).thenAnswer((_) async => const Left(_failure));
    bloc.add(const NotificationSettingsStarted());
    await settle();

    bloc.add(const NotificationKindToggled(_general, enabled: false));
    await settle();
    expect(bloc.state.settings, const NotificationSettingList([_general]));
    expect(bloc.state.failure, _failure);
    expect(bloc.state.toggleButtons, {
      NotificationKind.general: ButtonStatus.enabled,
    });

    bloc.add(const NotificationSettingsNoticeShown());
    await settle();
    expect(bloc.state.failure, isNull);
  });
}
