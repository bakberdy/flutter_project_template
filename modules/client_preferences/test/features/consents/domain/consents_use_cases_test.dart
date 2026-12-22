// The consent use cases on the sample data source.
import 'package:client_preferences/src/common/domain/entities/consent.dart';
import 'package:client_preferences/src/features/consents/domain/usecases/load_consents_use_case.dart';
import 'package:client_preferences/src/features/consents/domain/usecases/set_consent_use_case.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

T? ok<T>(Either<Failure, T> result) =>
    result.fold((_) => null, (value) => value);

void main() {
  late SampleSettingsDataSource source;

  setUp(() async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    source = sl<SampleSettingsDataSource>();
  });

  Future<List<Consent>> load(String language) async =>
      (await sl<LoadConsentsUseCase>()(language))
          .fold((_) => [], (choices) => choices.consents);

  test('the consents come in the asked language', () async {
    expect(
      (await load('en')).first.title,
      isNot((await load('ru')).first.title),
    );
    expect((await load('en')).map((c) => c.code), [
      'terms',
      'diagnostics',
      'product_updates',
    ]);
  });

  test('a change is recorded with the version shown', () async {
    final all = await load('en');
    final result = await sl<SetConsentUseCase>()(
      SetConsentParams(
        consents: all,
        code: 'diagnostics',
        granted: true,
        languageCode: 'en',
      ),
    );
    final updated = ok(result)?.consents;
    expect(updated?.map((c) => c.code), all.map((c) => c.code));
    expect(updated?.firstWhere((c) => c.code == 'diagnostics').granted, isTrue);
    expect(source.recorded, ['diagnostics:true']);
  });

  test(
    'the fixed consent, an unchanged value and an unknown code send nothing',
    () async {
      final all = await load('en');
      final useCase = sl<SetConsentUseCase>();
      for (final code in ['terms', 'diagnostics', 'unknown']) {
        final result = await useCase(
          SetConsentParams(
            consents: all,
            code: code,
            granted: false,
            languageCode: 'en',
          ),
        );
        expect(ok(result)?.consents, all);
      }
      expect(source.recorded, isEmpty);
      expect(source.calls.calls(SampleSettingsDataSource.recordConsentOp), 0);
    },
  );

  test('a failed change is a failure', () async {
    final all = await load('en');
    source.calls.failNextOffline(SampleSettingsDataSource.recordConsentOp);
    final result = await sl<SetConsentUseCase>()(
      SetConsentParams(
        consents: all,
        code: 'diagnostics',
        granted: true,
        languageCode: 'en',
      ),
    );
    expect(
      result.fold<Object?>((f) => f, (_) => null),
      isA<NoConnectionFailure>(),
    );
    expect(source.recorded, isEmpty);
  });
}
