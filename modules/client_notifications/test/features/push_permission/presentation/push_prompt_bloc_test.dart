import 'dart:async';

import 'package:client_notifications/src/common/domain/failures/push_settings_not_opened_failure.dart';
import 'package:client_notifications/src/features/push_permission/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/dismiss_push_prompt_use_case.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/enable_push_use_case.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/get_push_prompt_use_case.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/open_push_settings_use_case.dart';
import 'package:client_notifications/src/features/push_permission/presentation/blocs/push_prompt_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGet extends Mock implements GetPushPromptUseCase {}

class _MockEnable extends Mock implements EnablePushUseCase {}

class _MockDismiss extends Mock implements DismissPushPromptUseCase {}

class _MockSettings extends Mock implements OpenPushSettingsUseCase {}

void main() {
  late _MockGet get;
  late _MockEnable enable;
  late _MockDismiss dismiss;
  late _MockSettings settings;
  late PushPromptBloc bloc;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(PushPrompt.none);
  });

  setUp(() {
    get = _MockGet();
    enable = _MockEnable();
    dismiss = _MockDismiss();
    settings = _MockSettings();
    when(
      () => get(any()),
    ).thenAnswer((_) async => const Right(PushPrompt.explain));
    when(() => dismiss(any())).thenAnswer((_) async => const Right(null));
    bloc = PushPromptBloc(get, enable, dismiss, settings);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('"Turn on" loads and disables "Not now" until answered', () async {
    final pending = Completer<Either<Failure, PushPrompt>>();
    when(() => enable(any())).thenAnswer((_) => pending.future);
    bloc.add(const PushPromptChecked());
    await settle();
    expect(bloc.state.prompt, PushPrompt.explain);

    bloc.add(const PushEnablePressed());
    await settle();
    expect(bloc.state.enableButton, ButtonStatus.loading);
    expect(bloc.state.dismissButton, ButtonStatus.disabled);

    pending.complete(const Right(PushPrompt.denied));
    await settle();
    expect(bloc.state.prompt, PushPrompt.denied);
    expect(bloc.state.enableButton, ButtonStatus.enabled);
    expect(bloc.state.dismissButton, ButtonStatus.enabled);
  });

  test('"Open settings" loads while the settings open', () async {
    final pending = Completer<Either<Failure, void>>();
    when(() => settings(any())).thenAnswer((_) => pending.future);
    when(
      () => get(any()),
    ).thenAnswer((_) async => const Right(PushPrompt.denied));
    bloc.add(const PushPromptChecked());
    await settle();

    bloc.add(const PushSettingsPressed());
    await settle();
    expect(bloc.state.settingsButton, ButtonStatus.loading);

    pending.complete(const Right(null));
    await settle();
    expect(bloc.state.settingsButton, ButtonStatus.enabled);
  });

  test(
    'settings that did not open leave a failure until the next press',
    () async {
      const failure = PushSettingsNotOpenedFailure(source: 't');
      when(() => settings(any())).thenAnswer((_) async => const Left(failure));
      bloc.add(const PushSettingsPressed());
      await settle();
      expect(bloc.state.settingsFailure, failure);
      expect(bloc.state.settingsButton, ButtonStatus.enabled);

      when(() => settings(any())).thenAnswer((_) async => const Right(null));
      bloc.add(const PushSettingsPressed());
      await settle();
      expect(bloc.state.settingsFailure, isNull);
    },
  );

  test('a dismissal hides the prompt and remembers it', () async {
    bloc.add(const PushPromptChecked());
    await settle();

    bloc.add(const PushPromptDismissed());
    await settle();

    expect(bloc.state.prompt, PushPrompt.none);
    verify(() => dismiss(PushPrompt.explain)).called(1);
  });
}
