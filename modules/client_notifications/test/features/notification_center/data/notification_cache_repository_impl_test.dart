import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_center/data/datasources/notification_cache_local_data_source.dart';
import 'package:client_notifications/src/features/notification_center/data/repositories/notification_cache_repository_impl.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockLocalStorage extends Mock implements LocalStorage {}

void main() {
  late _MockSecureStorage storage;
  late _MockLocalStorage oldStorage;
  late Map<String, String> kept;
  late Map<String, String> old;
  late NotificationCacheLocalDataSource local;
  late NotificationCacheRepositoryImpl cache;

  final item = AppNotification(
    id: 'n-1',
    kind: NotificationKind.security,
    title: 'Title',
    message: 'Message',
    createdAt: DateTime.utc(2026),
    isRead: false,
  );

  setUp(() {
    storage = _MockSecureStorage();
    oldStorage = _MockLocalStorage();
    kept = {};
    old = {};
    when(() => storage.readAll()).thenAnswer((_) async => {...kept});
    when(() => storage.read(key: any(named: 'key'))).thenAnswer(
      (call) async => kept[call.namedArguments[#key]],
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
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer(
      (call) async => kept.remove(call.namedArguments[#key]),
    );
    when(() => oldStorage.readAll()).thenAnswer((_) async => {...old});
    when(() => oldStorage.delete(key: any(named: 'key'))).thenAnswer(
      (call) async => old.remove(call.namedArguments[#key]),
    );
    local = NotificationCacheLocalDataSourceImpl(storage, oldStorage);
    cache = NotificationCacheRepositoryImpl(local);
  });

  test('the list is written to the secure storage only', () async {
    expect((await cache.write('u-1', [item])).isRight(), isTrue);

    expect(kept.keys, ['notification_center_u-1']);
    expect(kept.values.single, contains('Message'));
    verifyNever(
      () => oldStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    );
    final read = (await cache.read('u-1')).getOrElse(() => null);
    expect(read?.single.props, item.props);
    expect((await cache.read('u-2')).getOrElse(() => [item]), isNull);
  });

  test('building it deletes the copies of older versions, unread', () async {
    old = {
      'notification_center_u-1': '[]',
      'notification_center_u-2': '[]',
      'theme': 'dark',
    };

    await NotificationCacheRepositoryImpl.create(local);

    expect(old, {'theme': 'dark'});
    expect(kept, isEmpty);
  });

  test('old copies that cannot be deleted do not stop the start', () async {
    when(() => oldStorage.readAll()).thenThrow(StateError('x'));

    await expectLater(
      NotificationCacheRepositoryImpl.create(local),
      completes,
    );
  });

  test('clear deletes the lists of every user and nothing else', () async {
    kept = {
      'notification_center_u-1': '[]',
      'notification_center_u-2': '[]',
      'current_user': '{}',
    };
    old = {'notification_center_u-1': '[]', 'theme': 'dark'};

    expect((await cache.clear()).isRight(), isTrue);

    expect(kept, {'current_user': '{}'});
    expect(old, {'theme': 'dark'});
  });

  test('clear empties the secure storage when the old one fails', () async {
    kept = {'notification_center_u-1': '[]'};
    when(() => oldStorage.readAll()).thenThrow(StateError('x'));

    expect((await cache.clear()).isLeft(), isTrue);

    expect(kept, isEmpty);
  });

  test('an unreadable value reads as no list', () async {
    kept = {'notification_center_u-1': 'not json'};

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
    when(() => storage.readAll()).thenThrow(StateError('x'));

    expect((await cache.read('u-1')).isLeft(), isTrue);
    expect((await cache.write('u-1', const [])).isLeft(), isTrue);
    expect((await cache.clear()).isLeft(), isTrue);
  });
}
