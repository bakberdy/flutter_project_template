// The consent use cases on the sample data source.
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_consents_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_consent_use_case.dart';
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
      (await sl<LoadConsentsUseCase>()(language)).getOrElse(() => []);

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
    final diagnostics = (await load('en')).firstWhere(
      (c) => c.code == 'diagnostics',
    );
    final result = await sl<SetConsentUseCase>()(
      SetConsentParams(consent: diagnostics, granted: true, languageCode: 'en'),
    );
    expect(ok(result)?.granted, isTrue);
    expect(source.recorded, ['diagnostics:true']);
  });

  test('the fixed consent and an unchanged value send nothing', () async {
    final all = await load('en');
    final terms = all.firstWhere((c) => c.code == 'terms');
    final diagnostics = all.firstWhere((c) => c.code == 'diagnostics');
    final useCase = sl<SetConsentUseCase>();
    await useCase(
      SetConsentParams(consent: terms, granted: false, languageCode: 'en'),
    );
    await useCase(
      SetConsentParams(
        consent: diagnostics,
        granted: false,
        languageCode: 'en',
      ),
    );
    expect(source.recorded, isEmpty);
    expect(source.calls.calls(SampleSettingsDataSource.recordConsentOp), 0);
  });

  test('a failed change is a failure', () async {
    final diagnostics = (await load('en')).firstWhere(
      (c) => c.code == 'diagnostics',
    );
    source.calls.failNextOffline(SampleSettingsDataSource.recordConsentOp);
    final result = await sl<SetConsentUseCase>()(
      SetConsentParams(consent: diagnostics, granted: true, languageCode: 'en'),
    );
    expect(
      result.fold<Object?>((f) => f, (_) => null),
      isA<NoConnectionFailure>(),
    );
    expect(source.recorded, isEmpty);
  });
}
