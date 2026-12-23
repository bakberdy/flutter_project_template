import 'dart:async';

import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_reading.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/opened_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_next_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/mark_all_notifications_read_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart';
import 'package:client_notifications/src/features/notification_center/presentation/blocs/notification_center_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadNotificationsUseCase {}

class _MockNext extends Mock implements LoadNextNotificationsUseCase {}

class _MockOpen extends Mock implements OpenNotificationUseCase {}

class _MockMarkAll extends Mock implements MarkAllNotificationsReadUseCase {}

final _unread = AppNotification(
  id: 'n1',
  kind: NotificationKind.general,
  title: 't',
  message: 'm',
  createdAt: DateTime(2026),
  isRead: false,
);
final _page = NotificationList(items: [_unread], nextCursor: 'c');
final _read = NotificationList(items: [_unread.asRead()], nextCursor: 'c');
const _failure = NoConnectionFailure(source: 't');
const _settings = NotificationTarget(
  type: NotificationTarget.notificationSettings,
);

void main() {
  late _MockLoad load;
  late _MockNext next;
  late _MockOpen open;
  late _MockMarkAll markAll;
  late NotificationCenterBloc bloc;

  setUpAll(() {
    registerFallbackValue(
      const LoadNotificationsParams(userId: '', languageCode: ''),
    );
    registerFallbackValue(
      const LoadNextNotificationsParams(
        shown: NotificationList(items: []),
        languageCode: '',
      ),
    );
    registerFallbackValue(
      OpenNotificationParams(shown: _page, tapped: _unread),
    );
    registerFallbackValue(const NotificationList(items: []));
  });

  setUp(() {
    load = _MockLoad();
    next = _MockNext();
    open = _MockOpen();
    markAll = _MockMarkAll();
    when(
      () => load(any()),
    ).thenAnswer((_) async => Right((list: _page, unread: 1)));
    bloc = NotificationCenterBloc('u-1', load, next, open, markAll);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> started() async {
    bloc.add(const NotificationCenterStarted(languageCode: 'en'));
    await settle();
  }

  test('started shows the list and enables "Read all"', () async {
    await started();

    expect(bloc.state.status.isSuccess, isTrue);
    expect(bloc.state.list, _page);
    expect(bloc.state.markAllButton, ButtonStatus.enabled);
  });

  test('a retry keeps the failure while Retry loads', () async {
    when(() => load(any())).thenAnswer((_) async => const Left(_failure));
    await started();
    expect(bloc.state.status, const StateStatus.error(_failure));

    final pending = Completer<Either<Failure, NotificationReading>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    bloc.add(const NotificationCenterRetried(languageCode: 'en'));
    await settle();
    expect(bloc.state.status, const StateStatus.error(_failure));
    expect(bloc.state.retryButton, ButtonStatus.loading);

    pending.complete(Right((list: _page, unread: 1)));
    await settle();
    expect(bloc.state.status.isSuccess, isTrue);
    expect(bloc.state.retryButton, ButtonStatus.enabled);
  });

  test('every count that was read is counted, also an unchanged one', () async {
    await started();
    expect((bloc.state.unread, bloc.state.unreadReads), (1, 1));
    bloc.add(const NotificationCenterRefreshed(languageCode: 'en'));
    await settle();
    expect((bloc.state.unread, bloc.state.unreadReads), (1, 2));
  });

  test('a silent refresh that fails keeps the list', () async {
    await started();
    when(() => load(any())).thenAnswer((_) async => const Left(_failure));

    bloc.add(
      const NotificationCenterRefreshed(languageCode: 'en', silent: true),
    );
    await settle();

    expect(bloc.state.status.isSuccess, isTrue);
    expect(bloc.state.list, _page);
  });

  test('"Read all" loads, then is disabled with nothing unread', () async {
    final pending = Completer<Either<Failure, NotificationReading>>();
    when(() => markAll(any())).thenAnswer((_) => pending.future);
    await started();

    bloc.add(const NotificationsMarkAllPressed());
    await settle();
    expect(bloc.state.markAllButton, ButtonStatus.loading);

    pending.complete(Right((list: _read, unread: 0)));
    await settle();
    expect(bloc.state.list, _read);
    expect(bloc.state.markAllButton, ButtonStatus.disabled);
  });

  test('a failed "Read all" is shown once and stays enabled', () async {
    when(() => markAll(any())).thenAnswer((_) async => const Left(_failure));
    await started();

    bloc.add(const NotificationsMarkAllPressed());
    await settle();
    expect(bloc.state.markAllFailure, _failure);
    expect(bloc.state.markAllButton, ButtonStatus.enabled);

    bloc.add(const NotificationMarkAllNoticeShown());
    await settle();
    expect(bloc.state.markAllFailure, isNull);
  });

  test('a tap shows the item read and opens its screen once', () async {
    when(() => open(any())).thenAnswer(
      (_) async => Right(OpenedNotification(list: _read, target: _settings)),
    );
    await started();

    bloc.add(NotificationTapped(_unread));
    await settle();
    expect(bloc.state.list, _read);
    expect(bloc.state.opening, _settings);

    bloc.add(const NotificationOpenHandled());
    await settle();
    expect(bloc.state.opening, isNull);
  });

  test('a failed next page keeps the list', () async {
    when(() => next(any())).thenAnswer((_) async => const Left(_failure));
    await started();

    bloc.add(const NotificationNextPageRequested(languageCode: 'en'));
    await settle();

    expect(bloc.state.list, _page);
    expect(bloc.state.nextPageStatus, const StateStatus.error(_failure));
    // The end of the list reads nothing more until "Load more" is pressed.
    expect(bloc.state.nextPageButton, ButtonStatus.disabled);
    expect(bloc.state.loadMoreButton, ButtonStatus.enabled);
  });

  test('the next page is offered while one can be read', () async {
    final last = NotificationList(items: [_unread, _unread.asRead()]);
    final pending = Completer<Either<Failure, NotificationList>>();
    when(() => next(any())).thenAnswer((_) => pending.future);
    await started();
    expect(bloc.state.nextPageButton, ButtonStatus.enabled);

    bloc.add(const NotificationNextPageRequested(languageCode: 'en'));
    await settle();
    expect(bloc.state.nextPageButton, ButtonStatus.loading);
    expect(bloc.state.nextPageStatus.isLoading, isTrue);

    pending.complete(Right(last));
    await settle();
    expect(bloc.state.list, last);
    expect(bloc.state.nextPageButton, ButtonStatus.disabled);
  });

  test('"Load more" loads on its own button and reads the page', () async {
    when(() => next(any())).thenAnswer((_) async => const Left(_failure));
    await started();
    bloc.add(const NotificationNextPageRequested(languageCode: 'en'));
    await settle();

    final pending = Completer<Either<Failure, NotificationList>>();
    when(() => next(any())).thenAnswer((_) => pending.future);
    bloc.add(const NotificationLoadMorePressed(languageCode: 'en'));
    await settle();
    expect(bloc.state.loadMoreButton, ButtonStatus.loading);
    expect(bloc.state.nextPageStatus.isError, isTrue);

    pending.complete(Right(_page));
    await settle();
    expect(bloc.state.nextPageStatus.isSuccess, isTrue);
    expect(bloc.state.loadMoreButton, ButtonStatus.enabled);
    expect(bloc.state.nextPageButton, ButtonStatus.enabled);
  });
}
