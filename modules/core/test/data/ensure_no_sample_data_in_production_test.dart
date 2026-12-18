import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

abstract interface class _Things {}

class _SampleThings implements _Things, SampleDataSource {}

class _RealThings implements _Things {}

void main() {
  late GetIt container;

  setUp(() => container = GetIt.asNewInstance());

  void check({required bool isProduction, bool allowSampleData = false}) =>
      ensureNoSampleDataInProduction(
        container,
        remoteDataSources: const [_Things],
        isProduction: isProduction,
        allowSampleData: allowSampleData,
      );

  test('a production build with a sample data source fails at once', () {
    container.registerLazySingleton<_Things>(_SampleThings.new);

    expect(
      () => check(isProduction: true),
      throwsA(
        isA<SampleDataInProductionError>().having(
          (error) => error.message,
          'message',
          allOf(contains('_SampleThings'), contains('ALLOW_SAMPLE_DATA')),
        ),
      ),
    );
  });

  test('the configuration can allow sample data in production', () {
    container.registerLazySingleton<_Things>(_SampleThings.new);

    check(isProduction: true, allowSampleData: true);
  });

  test('a development build runs on sample data', () {
    container.registerLazySingleton<_Things>(_SampleThings.new);

    check(isProduction: false);
  });

  test('a production build with a real data source starts', () {
    container.registerLazySingleton<_Things>(_RealThings.new);

    check(isProduction: true);
  });

  test('an interface nobody registered is skipped', () {
    check(isProduction: true);
  });
}
