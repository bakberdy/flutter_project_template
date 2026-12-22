import 'package:client_notifications/src/features/notification_center/data/repositories/notification_cache_repository_impl.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements LocalStorage {}

void main() {
  late _MockStorage storage;
  late NotificationCacheRepositoryImpl cache;

  setUp(() {
    storage = _MockStorage();
    cache = NotificationCacheRepositoryImpl(storage);
  });

  test('an unreadable value reads as no list', () async {
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'not json');

    expect((await cache.read('u-1')).getOrElse(() => const []), isNull);
  });

  test('a storage error is a failure', () async {
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenThrow(StateError('x'));
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(StateError('x'));

    expect((await cache.read('u-1')).isLeft(), isTrue);
    expect((await cache.write('u-1', const [])).isLeft(), isTrue);
  });
}
