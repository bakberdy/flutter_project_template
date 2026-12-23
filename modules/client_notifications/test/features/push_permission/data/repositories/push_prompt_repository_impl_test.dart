import 'package:client_notifications/src/features/push_permission/data/datasources/push_prompt_local_data_source.dart';
import 'package:client_notifications/src/features/push_permission/data/repositories/push_prompt_repository_impl.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements LocalStorage {}

void main() {
  late _MockStorage storage;
  late Map<String, String> kept;
  late PushPromptRepositoryImpl prompts;

  setUp(() {
    storage = _MockStorage();
    kept = {};
    when(() => storage.containsKey(key: any(named: 'key'))).thenAnswer(
      (call) async => kept.containsKey(call.namedArguments[#key]),
    );
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async {
      kept[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    prompts = PushPromptRepositoryImpl(PushPromptLocalDataSourceImpl(storage));
  });

  test('nothing was answered on a new device', () async {
    expect((await prompts.explanationShown()).getOrElse(() => true), isFalse);
    expect(
      (await prompts.deniedBannerDismissed()).getOrElse(() => true),
      isFalse,
    );
  });

  test('each answer is kept on its own', () async {
    expect((await prompts.markExplanationShown()).isRight(), isTrue);

    expect(kept.keys, ['push_explanation_shown']);
    expect((await prompts.explanationShown()).getOrElse(() => false), isTrue);
    expect(
      (await prompts.deniedBannerDismissed()).getOrElse(() => true),
      isFalse,
    );

    expect((await prompts.markDeniedBannerDismissed()).isRight(), isTrue);

    expect(kept.keys, contains('push_denied_banner_dismissed'));
    expect(
      (await prompts.deniedBannerDismissed()).getOrElse(() => false),
      isTrue,
    );
  });

  test('a storage error is a failure', () async {
    when(
      () => storage.containsKey(key: any(named: 'key')),
    ).thenThrow(StateError('x'));
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(StateError('x'));

    expect((await prompts.explanationShown()).isLeft(), isTrue);
    expect((await prompts.deniedBannerDismissed()).isLeft(), isTrue);
    expect((await prompts.markExplanationShown()).isLeft(), isTrue);
    expect((await prompts.markDeniedBannerDismissed()).isLeft(), isTrue);
  });
}
