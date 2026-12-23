// The center use cases on the sample data source.
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_reading.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/forget_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_next_notifications_use_case.dart';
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
  // The count the last use case read.
  late int? unread;

  setUp(() async {
    final env = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(userId: 'u-1'),
    );
    addTearDown(env.dispose);
    unread = null;
    await sl<UserRepository>().getCurrentUser();
    await pumpEventQueue(); // The user is saved after the answer.
    source = sl<SampleNotificationDataSource>();
  });

  Future<Either<Failure, NotificationList>> load() async {
    final result = await sl<LoadNotificationsUseCase>()(
      const LoadNotificationsParams(userId: 'u-1', languageCode: 'en'),
    );
    return result.map((NotificationReading reading) {
      unread = reading.unread;
      return reading.list;
    });
  }

  Future<Either<Failure, NotificationList>> next(NotificationList shown) =>
      sl<LoadNextNotificationsUseCase>()(
        LoadNextNotificationsParams(shown: shown, languageCode: 'en'),
      );

  Future<NotificationTarget?> open(
    NotificationList shown,
    AppNotification item,
  ) async {
    final opened = must(
      await sl<OpenNotificationUseCase>()(
        OpenNotificationParams(shown: shown, tapped: item),
      ),
    );
    unread = opened.unread;
    return opened.target;
  }

  test('the first page is newest first and returns the unread count', () async {
    final page = must(await load());
    expect(page.items.length, 6);
    expect(page.nextCursor, isNull);
    expect(page.fromCache, isFalse);
    expect(page.items.first.kind, NotificationKind.security);
    expect(unread, 3);
  });

  test('a long list comes page by page, each added to the list', () async {
    source.seed(45);
    final first = must(await load());
    expect(first.items.length, 20);
    final second = must(await next(first));
    expect(second.items.length, 40);
    expect(second.items[20].id, 'n20');
    final third = must(await next(second));
    expect(third.items.length, 45);
    expect(third.nextCursor, isNull);
    expect(third.canLoadMore, isFalse);
    expect(must(await next(third)), third);
  });

  test('the kept copy reads no next page', () async {
    const kept = NotificationList(items: [], nextCursor: 'c', fromCache: true);
    expect(must(await next(kept)), kept);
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

  test('a page that arrives after the user signed out is not kept', () async {
    final loading = load();
    await sl<UserRepository>().forgetSavedUser();
    expect(must(await loading).items, isNotEmpty);

    source.calls.failNextOffline(SampleNotificationDataSource.listOp);
    expect((await load()).isLeft(), isTrue);
  });

  test('forgotten notifications are not shown offline', () async {
    await load();
    must(await sl<ForgetNotificationsUseCase>()(const NoParams()));
    source.calls.failNextOffline(SampleNotificationDataSource.listOp);
    expect((await load()).isLeft(), isTrue);
  });

  test('opening an unread item reads it and follows its target', () async {
    final page = must(await load());
    final item = page.items.firstWhere((i) => i.id == 'sample-system');
    final opened = must(
      await sl<OpenNotificationUseCase>()(
        OpenNotificationParams(shown: page, tapped: item),
      ),
    );
    expect(opened.target?.type, NotificationTarget.notificationSettings);
    expect(
      opened.list.items.firstWhere((i) => i.id == 'sample-system').isRead,
      isTrue,
    );
    expect(opened.unread, 2);
  });

  test('an item without a target leads nowhere', () async {
    final page = must(await load());
    final item = page.items.firstWhere((i) => i.target == null);
    expect(await open(page, item), isNull);
  });

  test('a failed read never blocks the target', () async {
    final page = must(await load());
    final item = page.items.firstWhere((i) => i.id == 'sample-system');
    source.calls.failNextOffline(SampleNotificationDataSource.markReadOp);
    expect(
      (await open(page, item))?.type,
      NotificationTarget.notificationSettings,
    );
    expect(unread, isNull);
  });

  test('read all returns a count of none', () async {
    final page = must(await load());
    final read = must(await sl<MarkAllNotificationsReadUseCase>()(page));
    expect(read.list.hasUnread, isFalse);
    expect(read.unread, 0);
    expect(
      ok(await load())?.items.every((AppNotification i) => i.isRead),
      isTrue,
    );
  });
}
