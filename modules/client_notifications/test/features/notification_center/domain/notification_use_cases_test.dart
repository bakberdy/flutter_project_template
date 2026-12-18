// The center use cases on the sample data source.
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/mark_all_notifications_read_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

T? ok<T>(Either<Failure, T> result) =>
    result.fold((_) => null, (value) => value);

T must<T>(Either<Failure, T> result) =>
    result.fold((failure) => throw StateError('$failure'), (value) => value);

void main() {
  late SampleNotificationDataSource source;

  setUp(() async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    source = sl<SampleNotificationDataSource>();
  });

  Future<Either<Failure, NotificationList>> load({String? cursor}) =>
      sl<LoadNotificationsUseCase>()(
        LoadNotificationsParams(
          userId: 'u-1',
          languageCode: 'en',
          cursor: cursor,
        ),
      );

  test('the first page is newest first and sets the badge', () async {
    final page = must(await load());
    expect(page.items.length, 6);
    expect(page.nextCursor, isNull);
    expect(page.fromCache, isFalse);
    expect(page.items.first.kind, NotificationKind.security);
    expect(sl<NotificationUnreadTracker>().count, 3);
  });

  test('a long list comes page by page', () async {
    source.seed(45);
    final first = ok(await load());
    expect(first?.items.length, 20);
    final second = ok(await load(cursor: first?.nextCursor));
    expect(second?.items.first.id, 'n20');
    final third = ok(await load(cursor: second?.nextCursor));
    expect(third?.items.length, 5);
    expect(third?.nextCursor, isNull);
  });

  test('offline the kept first page is shown, marked as kept', () async {
    await load();
    source.calls.failNextOffline(SampleNotificationDataSource.listOp);
    final kept = ok(await load());
    expect(kept?.fromCache, isTrue);
    expect(kept?.items.length, 6);
  });

  test('offline with nothing kept is a failure', () async {
    source.calls.failNextOffline(SampleNotificationDataSource.listOp);
    expect((await load()).fold((f) => f, (_) => null), isA<Failure>());
  });

  test('opening an unread item reads it and follows its target', () async {
    final page = must(await load());
    final item = page.items.firstWhere((i) => i.id == 'sample-system');
    final path = ok(await sl<OpenNotificationUseCase>()(item));
    expect(path, ClientNotificationsPaths.settings);
    expect(sl<NotificationUnreadTracker>().count, 2);
  });

  test('an item without a target leads nowhere', () async {
    final page = must(await load());
    final item = page.items.firstWhere((i) => i.target == null);
    expect(ok(await sl<OpenNotificationUseCase>()(item)), isNull);
  });

  test('a failed read never blocks the target', () async {
    final page = must(await load());
    final item = page.items.firstWhere((i) => i.id == 'sample-system');
    source.calls.failNextOffline(SampleNotificationDataSource.markReadOp);
    final path = ok(await sl<OpenNotificationUseCase>()(item));
    expect(path, ClientNotificationsPaths.settings);
    expect(sl<NotificationUnreadTracker>().count, 3);
  });

  test('read all clears the badge', () async {
    await load();
    final count = ok(
      await sl<MarkAllNotificationsReadUseCase>()(const NoParams()),
    );
    expect(count, 0);
    expect(sl<NotificationUnreadTracker>().count, 0);
    expect(
      ok(await load())?.items.every((AppNotification i) => i.isRead),
      isTrue,
    );
  });
}
