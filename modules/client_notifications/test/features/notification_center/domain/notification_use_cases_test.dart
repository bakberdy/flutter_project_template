import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRepository extends Mock implements NotificationRepository {}

class _MemoryCache implements NotificationCache {
  final Map<String, List<AppNotification>> store = {};

  @override
  FutureEither<List<AppNotification>?> read(String userId) async =>
      Right(store[userId]);

  @override
  FutureEither<Unit> write(String userId, List<AppNotification> items) async {
    store[userId] = items;
    return const Right(unit);
  }

  @override
  FutureEither<Unit> clear(String userId) async {
    store.remove(userId);
    return const Right(unit);
  }
}

AppNotification _item(
  String id, {
  NotificationKind type = NotificationKind.eventChanged,
  bool isRead = false,
  NotificationTarget target = const NotificationTarget(
    type: NotificationTargetType.event,
    eventId: 'e-1',
  ),
}) => AppNotification(
  id: id,
  type: type,
  title: 'Title',
  message: 'Message',
  target: target,
  createdAt: DateTime.utc(2026, 12, 2, 8),
  isRead: isRead,
);

void main() {
  late _MockRepository repository;
  late _MemoryCache cache;
  late NotificationUnreadTracker unread;

  setUp(() {
    repository = _MockRepository();
    cache = _MemoryCache();
    unread = NotificationUnreadTracker();
  });

  group('LoadNotificationsUseCase', () {
    test('keeps the list and counts unread items without chat items', () async {
      when(() => repository.list()).thenAnswer(
        (_) async => Right([
          _item('a'),
          _item('b', type: NotificationKind.chatMessage),
          _item('c', isRead: true),
        ]),
      );

      final result = await LoadNotificationsUseCase(
        repository,
        cache,
        unread,
      )('u-1');

      expect(result.getOrElse(() => throw StateError('')).fromCache, isFalse);
      expect(cache.store['u-1'], hasLength(3));
      expect(unread.count, 1);
    });

    test(
      'falls back to the kept list when the server cannot be reached',
      () async {
        cache.store['u-1'] = [_item('a')];
        when(() => repository.list()).thenAnswer(
          (_) async => const Left(NoConnectionFailure(source: 'test')),
        );

        final result = await LoadNotificationsUseCase(
          repository,
          cache,
          unread,
        )('u-1');
        final list = result.getOrElse(() => throw StateError(''));

        expect(list.fromCache, isTrue);
        expect(list.items.single.id, 'a');
      },
    );

    test('never shows the list kept for another user', () async {
      cache.store['u-2'] = [_item('x')];
      when(() => repository.list()).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result = await LoadNotificationsUseCase(
        repository,
        cache,
        unread,
      )('u-1');

      expect(result.isLeft(), isTrue);
    });
  });

  group('OpenNotificationUseCase', () {
    test(
      'marks an unread item read, lowers the badge and names the target',
      () async {
        when(() => repository.markRead('a'))
            .thenAnswer((_) async => const Right(2));
        unread.setCount(3);

        final result = await OpenNotificationUseCase(repository, unread)(
          _item('a'),
        );

        expect(unread.count, 2);
        expect(
          result.getOrElse(() => null),
          ClientEventsPaths.eventPageOf('e-1'),
        );
      },
    );

    test(
      'opens the target even when marking fails; a read item is not marked',
      () async {
        when(() => repository.markRead('a')).thenAnswer(
          (_) async => const Left(NoConnectionFailure(source: 'test')),
        );
        final useCase = OpenNotificationUseCase(repository, unread);

        final failed = await useCase(
          _item(
            'a',
            target: const NotificationTarget(
              type: NotificationTargetType.chat,
              eventId: 'e-9',
            ),
          ),
        );
        await useCase(_item('b', isRead: true));

        expect(failed.getOrElse(() => null), ClientChatsPaths.chatOf('e-9'));
        verifyNever(() => repository.markRead('b'));
      },
    );

    test('a request target without an id opens My requests', () async {
      final result = await OpenNotificationUseCase(repository, unread)(
        _item(
          'a',
          isRead: true,
          target: const NotificationTarget(
            type: NotificationTargetType.request,
          ),
        ),
      );

      expect(result.getOrElse(() => null), ClientProfilePaths.myRequests);
    });
  });
}
