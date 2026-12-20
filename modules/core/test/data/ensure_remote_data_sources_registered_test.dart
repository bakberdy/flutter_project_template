import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

abstract interface class _Orders {}

abstract interface class _Payments {}

class _HttpOrders implements _Orders {}

void main() {
  late GetIt container;

  setUp(() => container = GetIt.asNewInstance());
  tearDown(() => container.reset());

  test('passes when every data source is registered', () {
    container.registerSingleton<_Orders>(_HttpOrders());

    expect(
      () => ensureRemoteDataSourcesRegistered(
        container,
        remoteDataSources: const [_Orders],
      ),
      returnsNormally,
    );
  });

  test('names every data source that has no implementation', () {
    container.registerSingleton<_Orders>(_HttpOrders());

    expect(
      () => ensureRemoteDataSourcesRegistered(
        container,
        remoteDataSources: const [_Orders, _Payments, ApiErrorInterpreter],
      ),
      throwsA(
        isA<MissingRemoteDataSourceError>().having(
          (error) => error.message,
          'message',
          allOf(
            contains('_Payments'),
            contains('ApiErrorInterpreter'),
            isNot(contains('_Orders')),
          ),
        ),
      ),
    );
  });
}
